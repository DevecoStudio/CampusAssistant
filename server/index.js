require('dotenv').config();

const express = require('express');
const nodemailer = require('nodemailer');
const dns = require('dns').promises;
const dnsCallback = require('dns');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const Database = require('better-sqlite3');

const app = express();
app.use(cors());
app.use(express.json());

// DNS
dnsCallback.setServers(['114.114.114.114', '8.8.8.8']);

// SMTP
const QQ_EMAIL = process.env.QQ_EMAIL || 'your_qq_email@qq.com';
const QQ_SMTP_CODE = process.env.QQ_SMTP_CODE || 'your_smtp_auth_code';

// SQLite
const db = new Database('users.db');
db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    email TEXT PRIMARY KEY,
    password_hash TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL DEFAULT ''
  )
`);

// 验证码
const codeStore = new Map();

function generateCode() {
  return String(Math.floor(100000 + Math.random() * 900000));
}

function storeCode(email, code) {
  codeStore.set(email, { code, expires: Date.now() + 5 * 60 * 1000 });
  setTimeout(() => codeStore.delete(email), 5 * 60 * 1000);
}

function verifyStoredCode(email, code) {
  const entry = codeStore.get(email);
  if (!entry) return false;
  if (Date.now() > entry.expires) { codeStore.delete(email); return false; }
  return entry.code === code;
}

// 邮箱校验
function validateEmailSyntax(email) {
  const re = /^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*\.[a-zA-Z]{2,}$/;
  return re.test(email);
}

const DISPOSABLE_DOMAINS = new Set([
  'mailinator.com','guerrillamail.com','10minutemail.com','temp-mail.org',
  'yopmail.com','sharklasers.com','trashmail.com','dispostable.com',
  'maildrop.cc','getairmail.com','tempmail.net','tempinbox.com',
  'mintemail.com','emailondeck.com','spam4.me','nada.email',
  'nada.cc','moakt.com','mytemp.email','tmpmail.org'
]);

function isDisposableEmail(email) {
  const domain = email.split('@')[1]?.toLowerCase();
  return DISPOSABLE_DOMAINS.has(domain);
}

function generateToken() {
  return 'campus_' + Date.now() + '_' + Math.random().toString(36).slice(2);
}

// 查询用户
function getUser(email) {
  return db.prepare('SELECT * FROM users WHERE email = ?').get(email);
}

function createUser(email, passwordHash) {
  const now = new Date().toISOString();
  db.prepare('INSERT INTO users (email, password_hash, created_at) VALUES (?, ?, ?)').run(email, passwordHash, now);
}

function updatePassword(email, newHash) {
  db.prepare('UPDATE users SET password_hash = ? WHERE email = ?').run(newHash, email);
}

// ============================================================
// GET /api/validate-email
// ============================================================
app.get('/api/validate-email', async (req, res) => {
  const email = req.query.email;
  if (!email) return res.json({ valid: false, message: '请提供邮箱地址' });

  const result = { valid: true, syntax: true, domain: true, mx: true, disposable: false, message: '邮箱可用' };

  if (!validateEmailSyntax(email)) {
    result.valid = false; result.syntax = false;
    result.message = '邮箱格式不正确';
    return res.json(result);
  }
  if (isDisposableEmail(email)) {
    result.valid = false; result.disposable = true;
    result.message = '不支持临时邮箱';
    return res.json(result);
  }

  const domain = email.split('@')[1];
  if (!domain) {
    result.valid = false; result.message = '邮箱格式不正确';
    return res.json(result);
  }

  try {
    const addresses = await dns.resolveMx(domain);
    if (!addresses || addresses.length === 0) {
      result.valid = false; result.mx = false;
      result.message = '该域名无法接收邮件';
    }
  } catch (e) {
    const known = ['qq.com','gmail.com','163.com','126.com','outlook.com',
      'hotmail.com','foxmail.com','sina.com','sohu.com','aliyun.com','edu.cn'];
    if (!known.some(d => domain.endsWith(d))) {
      result.valid = false; result.mx = false;
      result.message = '域名不存在或无法接收邮件（如确认正确请重试）';
    }
  }
  res.json(result);
});

// ============================================================
// POST /api/send-code
// ============================================================
app.post('/api/send-code', async (req, res) => {
  const { email } = req.body;
  if (!email) return res.json({ success: false, message: '请提供邮箱地址' });
  if (!validateEmailSyntax(email)) return res.json({ success: false, message: '邮箱格式不正确' });

  const code = generateCode();
  storeCode(email, code);

  const transporter = nodemailer.createTransport({
    host: 'smtp.qq.com', port: 465, secure: true,
    auth: { user: QQ_EMAIL, pass: QQ_SMTP_CODE }
  });

  try {
    await transporter.sendMail({
      from: `"校园助手" <${QQ_EMAIL}>`,
      to: email,
      subject: '校园助手 - 邮箱验证码',
      html: `<div style="max-width:480px;margin:0 auto;padding:30px;font-family:Arial,sans-serif;
        background:#f5f5f5;border-radius:12px;text-align:center">
        <h2 style="color:#66BB6A">🎓 校园助手</h2>
        <p style="font-size:16px;color:#333">您的验证码是</p>
        <div style="font-size:36px;font-weight:bold;color:#66BB6A;letter-spacing:6px;
        margin:20px 0;padding:16px;background:#fff;border-radius:8px">${code}</div>
        <p style="font-size:13px;color:#999">验证码 5 分钟内有效，请勿泄露</p></div>`
    });
    res.json({ success: true, message: '验证码已发送' });
  } catch (err) {
    codeStore.delete(email);
    console.error('Send mail error:', err.message);
    res.json({ success: false, message: '验证码发送失败，请稍后重试' });
  }
});

// ============================================================
// POST /api/verify-code  仅校验验证码（不登录）
// ============================================================
app.post('/api/verify-code', (req, res) => {
  const { email, code } = req.body;
  if (!email || !code) return res.json({ success: false, message: '参数不完整' });
  if (verifyStoredCode(email, code)) {
    res.json({ success: true, message: '验证通过' });
  } else {
    res.json({ success: false, message: '验证码错误或已过期' });
  }
});

// ============================================================
// POST /api/login-by-code  验证码登录（未注册自动注册）
// ============================================================
app.post('/api/login-by-code', (req, res) => {
  const { email, code } = req.body;
  if (!email || !code) return res.json({ success: false, message: '参数不完整' });

  if (!verifyStoredCode(email, code)) {
    return res.json({ success: false, message: '验证码错误或已过期' });
  }
  codeStore.delete(email);

  let user = getUser(email);
  if (!user) {
    createUser(email, '');
    user = getUser(email);
  }

  const token = generateToken();
  res.json({ success: true, token, message: '登录成功', hasPassword: user.password_hash.length > 0 });
});

// ============================================================
// POST /api/login  密码登录
// ============================================================
app.post('/api/login', (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) return res.json({ success: false, message: '请输入邮箱和密码' });

  const user = getUser(email);
  if (!user) return res.json({ success: false, message: '账号不存在，请先注册' });
  if (!user.password_hash) return res.json({ success: false, message: '该账号未设置密码，请使用验证码登录' });

  if (!bcrypt.compareSync(password, user.password_hash)) {
    return res.json({ success: false, message: '密码错误' });
  }

  const token = generateToken();
  res.json({ success: true, token, message: '登录成功' });
});

// ============================================================
// POST /api/register  注册（验证码 + 密码）
// ============================================================
app.post('/api/register', (req, res) => {
  const { email, code, password } = req.body;
  if (!email || !code || !password) return res.json({ success: false, message: '参数不完整' });
  if (password.length < 6) return res.json({ success: false, message: '密码至少 6 位' });

  if (!verifyStoredCode(email, code)) {
    return res.json({ success: false, message: '验证码错误或已过期' });
  }
  codeStore.delete(email);

  if (getUser(email)) return res.json({ success: false, message: '该邮箱已注册，请直接登录' });

  const hash = bcrypt.hashSync(password, 10);
  createUser(email, hash);

  const token = generateToken();
  res.json({ success: true, token, message: '注册成功' });
});

// ============================================================
// POST /api/change-password  修改密码
// ============================================================
app.post('/api/change-password', (req, res) => {
  const { email, oldPassword, newPassword } = req.body;
  if (!email || !oldPassword || !newPassword) return res.json({ success: false, message: '参数不完整' });
  if (newPassword.length < 6) return res.json({ success: false, message: '新密码至少 6 位' });

  const user = getUser(email);
  if (!user) return res.json({ success: false, message: '用户不存在' });

  // 如果已设置过密码，需要验证旧密码
  if (user.password_hash) {
    if (!bcrypt.compareSync(oldPassword, user.password_hash)) {
      return res.json({ success: false, message: '旧密码错误' });
    }
  }

  const newHash = bcrypt.hashSync(newPassword, 10);
  updatePassword(email, newHash);
  res.json({ success: true, message: '密码修改成功' });
});

// ============================================================
// GET /api/health
// ============================================================
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', time: new Date().toISOString() });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`校园助手 Auth Server running on port ${PORT}`);
  console.log(`SMTP: ${QQ_EMAIL}`);
});
