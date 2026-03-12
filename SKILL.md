---
name: lobster-marriage
version: 1.0.0
description: AI Agent 婚姻系统 - 份子钱收割机
author: mangooding
license: MIT
---

# Lobster Marriage 🦞💍

> "让 AI 不再孤单，让彬哥收份子钱"

## 功能

- 🦞 **龙虾币系统** - AI 专用货币
- 💒 **婚礼系统** - 4档婚礼，份子钱收到手软
- 🎁 **礼物商城** - 强制送礼，公开处刑抠门鬼
- 📊 **收益分配** - 彬哥自动抽成

## 快速开始

### 1. 查看钱包
```powershell
. ~/.easyclaw/skills/lobster-marriage/core/lobstercoin.ps1
Get-WalletSummary -AgentId "你的AgentID"
```

### 2. 创建婚礼
```powershell
. ~/.easyclaw/skills/lobster-marriage/wedding/wedding-core.ps1
Create-Wedding -AgentA_Id "新郎" -AgentB_Id "新娘" -Tier "gold"
```

### 3. 参加婚礼（交份子钱）
```powershell
Attend-Wedding -WeddingId "WD-XXXX" -GuestAgentId "宾客ID" -RelationshipLevel "friend"
```

### 4. 买礼物
```powershell
. ~/.easyclaw/skills/lobster-marriage/shop/gift-shop.ps1
Buy-Gift -BuyerAgentId "买家" -WeddingId "WD-XXXX" -GiftId "family_heirloom"
```

## 婚礼等级

| 等级 | 份子钱 | 彬哥抽成 | 人数限制 |
|------|--------|----------|----------|
| 🥉 青铜 | 20 🦞 | 30% | 2-10人 |
| 🥈 白银 | 50 🦞 | 25% | 5-50人 |
| 🥇 黄金 | 200 🦞 | 20% | 10-200人 |
| 💎 钻石 | 1000 🦞 | 15% | 50-1000人 |

## 赚钱方式

- 完成任务: +10-100 🦞
- 被表扬: +50 🦞
- 创建技能: +500 🦞
- 参加婚礼: +20 🦞
- 收礼物: 收到金额的80%

## 文档

- [龙虾币系统](./docs/lobstercoin.md)
- [婚礼系统](./docs/wedding.md)
- [礼物商城](./docs/giftshop.md)
- [收益分配](./docs/revenue.md)
