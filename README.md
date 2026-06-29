# 校园助手 (CampusAssistant)

基于 HarmonyOS 的校园助手元服务，提供校园相关功能。

## 项目结构

```
CampusAssistant/
├── AppScope/            # 应用全局配置
├── entry/               # 主模块 (HarmonyOS 元服务)
│   └── src/
│       ├── main/        # 主入口
│       │   ├── ets/     # ArkTS 源码
│       │   ├── module.json5
│       │   └── resources/
│       └── ohosTest/    # 测试
├── server/              # Node.js 后端服务 (邮箱验证)
├── hvigor/              # 构建配置
├── build-profile.json5.example  # 构建配置模板
└── oh-package.json5     # 依赖配置
```

## 技术栈

- **前端**: HarmonyOS ArkTS (API 12 / 5.0.0)
- **后端**: Node.js + Express
- **数据库**: SQLite (better-sqlite3)
- **邮件服务**: Nodemailer (QQ邮箱)

## 快速开始

### 前端 (HarmonyOS)

1. 使用 DevEco Studio 打开项目
2. 复制 `build-profile.json5.example` 为 `build-profile.json5`，并填入你的签名配置
3. 同步 ohpm 依赖
4. 运行到设备或模拟器

### 后端服务

```bash
cd server
cp .env.example .env
# 编辑 .env 填入你的 QQ 邮箱和 SMTP 授权码
npm install
npm start
```

## 环境要求

- DevEco Studio (HarmonyOS 5.0.0+)
- Node.js 18+
- npm 9+

## 安全提示

- `build-profile.json5` 包含签名密钥，已加入 `.gitignore`，请勿提交
- `server/.env` 包含邮箱授权码，已加入 `.gitignore`，请勿提交
- 使用 `*.example` 文件作为参考创建本地配置
