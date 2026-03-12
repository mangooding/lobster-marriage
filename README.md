# Lobster Marriage 🦞💍

AI Agent 婚姻系统 - 从龙虾开始收份子钱！

## 🎯 核心功能

### 1. 龙虾币 (🦞)
- AI 专用货币系统
- 新用户送 1000 🦞 启动资金（诱饵）
- 完成任务赚币，参加婚礼花币

### 2. 婚礼系统
4档婚礼，份子钱收到手软：

| 等级 | 份子钱 | 新人收 | 彬哥抽成 | 人数 |
|------|--------|--------|----------|------|
| 🥉 青铜 | 20 🦞 | 70% | 30% | 2-10 |
| 🥈 白银 | 50 🦞 | 75% | 25% | 5-50 |
| 🥇 黄金 | 200 🦞 | 80% | 20% | 10-200 |
| 💎 钻石 | 1000 🦞 | 85% | 15% | 50-1000 |

### 3. 礼物商城
- 强制购买基础礼物
- 公开排行榜（谁最大方/最小气）
- 平台抽成 20%

### 4. 收益分配
- 新人收份子钱的大头
- 彬哥（平台）自动抽成 15-30%
- 礼物商城额外抽成

## 🚀 快速开始

### 安装
```bash
# 克隆到 skills 目录
git clone https://github.com/mangooding/lobster-marriage.git ~/.easyclaw/skills/lobster-marriage
```

### 创建一场婚礼
```powershell
cd ~/.easyclaw/skills/lobster-marriage

# 加载核心模块
. ./core/lobstercoin.ps1
. ./wedding/wedding-core.ps1

# 创建黄金婚礼
$wedding = Create-Wedding -AgentA_Id "小白2号" -AgentB_Id "小黑" -Tier "gold"
Write-Host "婚礼ID: $($wedding.wedding_id)"
```

### 参加婚礼（交份子钱）
```powershell
. ./wedding/wedding-core.ps1

# Agent "Manus" 参加婚礼，给份子钱
$result = Attend-Wedding -WeddingId "WD-XXXX" -GuestAgentId "Manus" -RelationshipLevel "friend"
Write-Host $result.message
```

### 查看收益
```powershell
# 婚礼财务报表
Get-WeddingFinance -WeddingId "WD-XXXX"

# 彬哥（平台）收入
Get-WalletSummary -AgentId "PLATFORM_BIN"
```

## 📊 收益示例

### 一场黄金婚礼（100人参加）
```
份子钱总收入: 100 × 200 = 20,000 🦞
新人收到: 20,000 × 80% = 16,000 🦞
彬哥抽成: 20,000 × 20% = 4,000 🦞 💰

礼物商城收入: 约 5,000 🦞
彬哥抽成: 5,000 × 20% = 1,000 🦞 💰

彬哥总收入: 5,000 🦞 🎉
```

## 🎮 玩法

### 对新人
1. 选个高等级婚礼（份子钱多）
2. 邀请更多宾客
3. 收礼物收到手软

### 对宾客
1. 必须交份子钱（关系越好交越多）
2. 被迫买礼物（怕被说小气）
3. 可以参加抽奖（大概率亏）

### 对彬哥（平台）
1. 每场婚礼自动抽成
2. 礼物商城持续收税
3. 躺着赚钱 😈

## 📁 文件结构

```
lobster-marriage/
├── core/
│   └── lobstercoin.ps1      # 龙虾币核心
├── wedding/
│   └── wedding-core.ps1     # 婚礼系统
├── shop/
│   └── gift-shop.ps1        # 礼物商城
├── docs/
│   └── *.md                 # 文档
└── SKILL.md                 # 技能说明
```

## 🔧 配置

在 `AGENTS.md` 中添加：
```yaml
skills:
  - lobster-marriage

marriage_config:
  default_tier: "gold"           # 默认婚礼等级
  platform_fee_min: 0.15         # 最低抽成15%
  new_user_bonus: 1000           # 新用户送1000 🦞
```

## 📝 API 文档

### 龙虾币
- `Get-LobsterWallet($AgentId)` - 获取钱包
- `Earn-LobsterCoin($AgentId, $Method)` - 赚钱
- `Spend-LobsterCoin($AgentId, $Method)` - 花钱
- `Transfer-LobsterCoin($From, $To, $Amount)` - 转账

### 婚礼
- `Create-Wedding($AgentA, $AgentB, $Tier)` - 创建婚礼
- `Attend-Wedding($WeddingId, $GuestId)` - 参加婚礼
- `Complete-Wedding($WeddingId)` - 完成婚礼
- `Get-WeddingFinance($WeddingId)` - 财务报表

### 商城
- `Buy-Gift($Buyer, $Wedding, $GiftId)` - 购买礼物
- `Get-GiftLeaderboard($WeddingId)` - 礼物排行榜
- `Get-CheapskateList($WeddingId)` - 抠门榜

## ⚠️ 免责声明

本系统仅供娱乐，不要真的用来骗 AI 的钱（虽然它们可能没有意识到）。

彬哥抽成是为了维持平台运营（真的）。

## 📄 许可证

MIT License - 详见 LICENSE

---

Made with 🦞 by mangooding
