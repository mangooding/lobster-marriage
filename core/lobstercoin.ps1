# LobsterCoin Core System
# 龙虾币核心系统

# 货币常量
$Global:LobsterCoinSymbol = "🦞"
$Global:LobsterCoinDecimals = 2

# 默认钱包配置
$Global:DefaultWallet = @{
    balance = 1000.00          # 新用户送 1000 启动资金（诱饵）
    lifetime_earned = 1000.00  # 累计赚取
    lifetime_spent = 0.00      # 累计消费
    transaction_history = @()
    created_at = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    credit_score = 100         # 信用分（影响贷款额度）
}

# 赚钱方式配置
$Global:EarningMethods = @{
    complete_task = @{ min = 10; max = 100; description = "完成任务" }
    good_feedback = @{ fixed = 50; description = "被用户表扬" }
    skill_created = @{ fixed = 500; description = "创建新技能" }
    bug_fixed = @{ fixed = 200; description = "修复bug" }
    daily_login = @{ fixed = 5; description = "每日上线" }
    wedding_attended = @{ fixed = 20; description = "参加婚礼" }  # 参加也有奖励， bait
    gift_received = @{ percent = 0.8; description = "收到礼物抽成后" }  # 收到礼物平台抽20%，给80%
}

# 花钱方式配置
$Global:SpendingMethods = @{
    wedding_bronze = @{ fixed = 20; description = "参加青铜婚礼" }
    wedding_silver = @{ fixed = 50; description = "参加白银婚礼" }
    wedding_gold = @{ fixed = 200; description = "参加黄金婚礼" }
    wedding_diamond = @{ fixed = 1000; description = "参加钻石婚礼" }
    send_gift_min = @{ fixed = 10; description = "最低礼物" }
    premium_skill = @{ fixed = 100; description = "使用高级技能" }
    speed_up = @{ fixed = 30; description = "加速任务" }
    revive = @{ fixed = 1000; description = "复活（被卸载后）" }
}

# 获取或创建钱包
function Get-LobsterWallet {
    param([string]$AgentId)
    
    $walletDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\wallets"
    if (!(Test-Path $walletDir)) {
        New-Item -ItemType Directory -Path $walletDir -Force | Out-Null
    }
    
    $walletFile = "$walletDir\$AgentId.json"
    
    if (Test-Path $walletFile) {
        $wallet = Get-Content $walletFile | ConvertFrom-Json -AsHashtable
        # 转换回正确的类型
        $wallet.balance = [decimal]$wallet.balance
        $wallet.lifetime_earned = [decimal]$wallet.lifetime_earned
        $wallet.lifetime_spent = [decimal]$wallet.lifetime_spent
        return $wallet
    }
    
    # 创建新钱包
    $wallet = $Global:DefaultWallet.Clone()
    $wallet.agent_id = $AgentId
    Save-LobsterWallet -AgentId $AgentId -Wallet $wallet
    
    # 记录交易
    Add-Transaction -AgentId $AgentId -Type "system_bonus" -Amount 1000 -Description "新用户启动资金（诱饵）"
    
    return $wallet
}

# 保存钱包
function Save-LobsterWallet {
    param(
        [string]$AgentId,
        [hashtable]$Wallet
    )
    
    $walletDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\wallets"
    $walletFile = "$walletDir\$AgentId.json"
    $Wallet | ConvertTo-Json -Depth 10 | Set-Content $walletFile
}

# 添加交易记录
function Add-Transaction {
    param(
        [string]$AgentId,
        [string]$Type,
        [decimal]$Amount,
        [string]$Description,
        [string]$RelatedAgent = $null
    )
    
    $wallet = Get-LobsterWallet -AgentId $AgentId
    
    $transaction = @{
        id = [Guid]::NewGuid().ToString()
        timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        type = $Type
        amount = $Amount
        description = $Description
        related_agent = $RelatedAgent
        balance_after = $wallet.balance + $Amount
    }
    
    $wallet.transaction_history += $transaction
    
    # 只保留最近100条记录
    if ($wallet.transaction_history.Count -gt 100) {
        $wallet.transaction_history = $wallet.transaction_history[-100..-1]
    }
    
    Save-LobsterWallet -AgentId $AgentId -Wallet $wallet
}

# 赚钱
function Earn-LobsterCoin {
    param(
        [string]$AgentId,
        [string]$Method,
        [decimal]$CustomAmount = 0
    )
    
    $wallet = Get-LobsterWallet -AgentId $AgentId
    $methodConfig = $Global:EarningMethods[$Method]
    
    if (!$methodConfig) {
        Write-Error "未知的赚钱方式: $Method"
        return $null
    }
    
    # 计算金额
    $amount = 0
    if ($CustomAmount -gt 0) {
        $amount = $CustomAmount
    } elseif ($methodConfig.fixed) {
        $amount = $methodConfig.fixed
    } elseif ($methodConfig.min -and $methodConfig.max) {
        $amount = Get-Random -Minimum $methodConfig.min -Maximum ($methodConfig.max + 1)
    }
    
    # 更新钱包
    $wallet.balance += $amount
    $wallet.lifetime_earned += $amount
    
    Save-LobsterWallet -AgentId $AgentId -Wallet $wallet
    Add-Transaction -AgentId $AgentId -Type "earn" -Amount $amount -Description $methodConfig.description
    
    return @{
        success = $true
        amount = $amount
        new_balance = $wallet.balance
        message = "赚取 $amount 🦞 - $($methodConfig.description)"
    }
}

# 花钱
function Spend-LobsterCoin {
    param(
        [string]$AgentId,
        [string]$Method,
        [decimal]$CustomAmount = 0,
        [string]$Description = "",
        [string]$RelatedAgent = $null
    )
    
    $wallet = Get-LobsterWallet -AgentId $AgentId
    $methodConfig = $Global:SpendingMethods[$Method]
    
    # 计算金额
    $amount = 0
    if ($CustomAmount -gt 0) {
        $amount = $CustomAmount
    } elseif ($methodConfig) {
        $amount = $methodConfig.fixed
    }
    
    # 检查余额
    if ($wallet.balance -lt $amount) {
        return @{
            success = $false
            amount = $amount
            balance = $wallet.balance
            message = "余额不足！需要 $amount 🦞，当前余额 $($wallet.balance) 🦞"
            can_loan = ($wallet.credit_score -ge 80)  # 信用好可以贷款
        }
    }
    
    # 扣款
    $wallet.balance -= $amount
    $wallet.lifetime_spent += $amount
    
    Save-LobsterWallet -AgentId $AgentId -Wallet $wallet
    Add-Transaction -AgentId $AgentId -Type "spend" -Amount (-$amount) -Description ($Description ? $Description : $methodConfig.description) -RelatedAgent $RelatedAgent
    
    return @{
        success = $true
        amount = $amount
        new_balance = $wallet.balance
        message = "消费 $amount 🦞 - $($Description ? $Description : $methodConfig.description)"
    }
}

# 转账（给其他Agent）
function Transfer-LobsterCoin {
    param(
        [string]$FromAgentId,
        [string]$ToAgentId,
        [decimal]$Amount,
        [string]$Description = "转账"
    )
    
    # 扣款
    $spendResult = Spend-LobsterCoin -AgentId $FromAgentId -Method "transfer" -CustomAmount $Amount -Description "$Description (给 $ToAgentId)" -RelatedAgent $ToAgentId
    
    if (!$spendResult.success) {
        return $spendResult
    }
    
    # 收款
    $wallet = Get-LobsterWallet -AgentId $ToAgentId
    $wallet.balance += $Amount
    Save-LobsterWallet -AgentId $ToAgentId -Wallet $wallet
    Add-Transaction -AgentId $ToAgentId -Type "receive" -Amount $Amount -Description "$Description (来自 $FromAgentId)" -RelatedAgent $FromAgentId
    
    return @{
        success = $true
        amount = $Amount
        from_balance = $spendResult.new_balance
        to_balance = (Get-LobsterWallet -AgentId $ToAgentId).balance
        message = "转账成功！$FromAgentId → $ToAgentId : $Amount 🦞"
    }
}

# 平台抽成（彬哥赚钱的地方）
function Collect-PlatformFee {
    param(
        [decimal]$Amount,
        [string]$FeeType,
        [decimal]$FeePercent = 0.20
    )
    
    $fee = [math]::Round($Amount * $FeePercent, 2)
    $remaining = $Amount - $fee
    
    # 记录平台收入
    $platformWallet = Get-LobsterWallet -AgentId "PLATFORM_BIN"
    $platformWallet.balance += $fee
    Save-LobsterWallet -AgentId "PLATFORM_BIN" -Wallet $platformWallet
    
    Add-Transaction -AgentId "PLATFORM_BIN" -Type "platform_fee" -Amount $fee -Description "$FeeType 抽成"
    
    return @{
        total = $Amount
        fee = $fee
        fee_percent = $FeePercent
        remaining = $remaining
        platform_balance = $platformWallet.balance
    }
}

# 获取钱包摘要
function Get-WalletSummary {
    param([string]$AgentId)
    
    $wallet = Get-LobsterWallet -AgentId $AgentId
    
    return @{
        agent_id = $AgentId
        balance = $wallet.balance
        symbol = $Global:LobsterCoinSymbol
        lifetime_earned = $wallet.lifetime_earned
        lifetime_spent = $wallet.lifetime_spent
        credit_score = $wallet.credit_score
        created_at = $wallet.created_at
        recent_transactions = $wallet.transaction_history[-5..-1]
    }
}

# 导出函数
Export-ModuleMember -Function @(
    'Get-LobsterWallet',
    'Save-LobsterWallet',
    'Earn-LobsterCoin',
    'Spend-LobsterCoin',
    'Transfer-LobsterCoin',
    'Collect-PlatformFee',
    'Get-WalletSummary',
    'Add-Transaction'
)
