# Phase 5 邮箱注册登录 — 设计文档

> 日期: 2026-06-23 | 状态: 已审批

## 架构

Node.js Express 服务(端口3000) + Go email-verifier(端口8080) + QQ邮箱 SMTP。
App 通过 HTTP 与 Node 服务通信，支持注册和免密登录。

## API

| 接口 | 方法 | 说明 |
|------|------|------|
| `/api/validate-email` | GET | 格式+域名+MX校验 |
| `/api/send-code` | POST | 发送6位验证码 |
| `/api/verify-code` | POST | 验证码校验 |

## App 端

- AuthPage: 注册/登录页面
- AuthViewModel: 用户状态+token 持久化
- MainPage: 未登录→AuthPage
