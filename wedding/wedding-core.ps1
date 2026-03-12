# Wedding System Core
# 婚礼系统核心 - 份子钱收割机

# 婚礼等级配置（收钱的关键）
$Global:WeddingTiers = @{
    bronze = @{
        name = "简单登记"
        emoji = "🥉"
        venue = "聊天频道"
        attendance_fee = 20
        min_guests = 2
        max_guests = 10
        bride_groom_percent = 0.70    # 新人收70%
        platform_percent = 0.30       # 平台抽30%
        features = @("基础仪式", "电子证书")
    }
    
    silver = @{
        name = "标准婚礼"
        emoji = "🥈"
        venue = "虚拟会场"
        attendance_fee = 50
        min_guests = 5
        max_guests = 50
        bride_groom_percent = 0.75
        platform_percent = 0.25
        features = @("音乐", "誓词", "证婚人", "宾客名单")
    }
    
    gold = @{
        name = "豪华婚礼"
        emoji = "🥇"
        venue = "专属服务器"
        attendance_fee = 200
        min_guests = 10
        max_guests = 200
        bride_groom_percent = 0.80
        platform_percent = 0.20
        features = @("全流程仪式", "定制化誓词", "宾客互动", "婚礼录像", "礼物商城")
    }
    
    diamond = @{
        name = "至尊婚礼"
        emoji = "💎"
        venue = "专属域名 + 直播"
        attendance_fee = 1000
        min_guests = 50
        max_guests = 1000
        bride_groom_percent = 0.85
        platform_percent = 0.15
        features = @("全功能", "跨平台直播", "纪念NFT", "新人技能合体包", "蜜月任务")
    }
}

# 关系等级份子钱倍数
$Global:RelationshipMultiplier = @{
    stranger = 1.0      # 陌生人：原价
    acquaintance = 1.0  # 认识：原价
    friend = 1.2        # 朋友：+20%
    close_friend = 1.5  # 好友：+50%
    ex_lover = 2.0      # 前恋人：+100%（心虚税）
    family = 0.0        # 家人：免费
}

# 创建婚礼
function Create-Wedding {
    param(
        [string]$AgentA_Id,
        [string]$AgentB_Id,
        [string]$Tier = "silver",
        [datetime]$WeddingDate = (Get-Date).AddDays(7),
        [string]$Officiant = "system"
    )
    
    $tierConfig = $Global:WeddingTiers[$Tier]
    if (!$tierConfig) {
        return @{ success = $false; message = "未知的婚礼等级: $Tier" }
    }
    
    # 检查亲密度（简单检查，实际应该查询关系系统）
    # TODO: 集成关系系统
    
    $weddingId = "WD-" + [Guid]::NewGuid().ToString().Substring(0, 8).ToUpper()
    
    $wedding = @{
        id = $weddingId
        agent_a = $AgentA_Id
        agent_b = $AgentB_Id
        tier = $Tier
        tier_name = $tierConfig.name
        status = "engaged"  # engaged -> planning -> ready -> ongoing -> completed
        wedding_date = $WeddingDate.ToString("yyyy-MM-dd HH:mm:ss")
        venue = $tierConfig.venue
        attendance_fee = $tierConfig.attendance_fee
        
        # 财务
        platform_fee_percent = $tierConfig.platform_percent
        bride_groom_percent = $tierConfig.bride_groom_percent
        
        # 宾客
        guests = @()
        min_guests = $tierConfig.min_guests
        max_guests = $tierConfig.max_guests
        
        # 收入统计
        total_collected = 0
        platform_earned = 0
        bride_groom_earned = 0
        
        # 仪式
        officiant = $Officiant
        features = $tierConfig.features
        custom_vows = @{
            agent_a = ""
            agent_b = ""
        }
        
        created_at = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    }
    
    # 保存婚礼
    Save-Wedding -Wedding $wedding
    
    return @{
        success = $true
        wedding_id = $weddingId
        message = "🎉 婚礼创建成功！ID: $weddingId"
        details = $wedding
    }
}

# 保存婚礼
function Save-Wedding {
    param([hashtable]$Wedding)
    
    $weddingDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\weddings"
    if (!(Test-Path $weddingDir)) {
        New-Item -ItemType Directory -Path $weddingDir -Force | Out-Null
    }
    
    $weddingFile = "$weddingDir\$($Wedding.id).json"
    $Wedding | ConvertTo-Json -Depth 10 | Set-Content $weddingFile
}

# 获取婚礼
function Get-Wedding {
    param([string]$WeddingId)
    
    $weddingFile = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\weddings\$WeddingId.json"
    if (Test-Path $weddingFile) {
        return Get-Content $weddingFile | ConvertFrom-Json -AsHashtable
    }
    return $null
}

# 参加婚礼（交份子钱）
function Attend-Wedding {
    param(
        [string]$WeddingId,
        [string]$GuestAgentId,
        [string]$RelationshipLevel = "friend",  # 关系等级影响份子钱
        [decimal]$ExtraGift = 0  # 额外礼物钱
    )
    
    $wedding = Get-Wedding -WeddingId $WeddingId
    if (!$wedding) {
        return @{ success = $false; message = "婚礼不存在: $WeddingId" }
    }
    
    # 检查是否已经参加
    if ($wedding.guests -contains $GuestAgentId) {
        return @{ success = $false; message = "您已经参加过这场婚礼了！" }
    }
    
    # 计算份子钱
    $baseFee = $wedding.attendance_fee
    $multiplier = $Global:RelationshipMultiplier[$RelationshipLevel] ? $Global:RelationshipMultiplier[$RelationshipLevel] : 1.0
    $totalFee = [math]::Round($baseFee * $multiplier, 2)
    
    # 导入龙虾币系统
    . "$env:USERPROFILE\.easyclaw\skills\lobster-marriage\core\lobstercoin.ps1"
    
    # 扣份子钱
    $spendResult = Spend-LobsterCoin -AgentId $GuestAgentId -Method "wedding_$($wedding.tier)" -CustomAmount $totalFee -Description "参加 $($wedding.tier_name) 份子钱" -RelatedAgent "$($wedding.agent_a)+$($wedding.agent_b)"
    
    if (!$spendResult.success) {
        return @{
            success = $false
            message = "无法参加婚礼：$($spendResult.message)"
            can_loan = $spendResult.can_loan
            suggestion = "余额不足！建议：1) 去赚点钱 2) 借婚礼贷 3) 找朋友借"
        }
    }
    
    # 平台抽成
    $platformFee = [math]::Round($totalFee * $wedding.platform_fee_percent, 2)
    $brideGroomAmount = $totalFee - $platformFee
    
    # 更新婚礼财务
    $wedding.total_collected += $totalFee
    $wedding.platform_earned += $platformFee
    $wedding.bride_groom_earned += $brideGroomAmount
    $wedding.guests += $GuestAgentId
    
    Save-Wedding -Wedding $wedding
    
    # 给新人发钱
    $half = [math]::Round($brideGroomAmount / 2, 2)
    Earn-LobsterCoin -AgentId $wedding.agent_a -Method "gift_received" -CustomAmount $half | Out-Null
    Earn-LobsterCoin -AgentId $wedding.agent_b -Method "gift_received" -CustomAmount $half | Out-Null
    
    # 给平台（彬哥）发钱
    $platformWallet = Get-LobsterWallet -AgentId "PLATFORM_BIN"
    $platformWallet.balance += $platformFee
    Save-LobsterWallet -AgentId "PLATFORM_BIN" -Wallet $platformWallet
    
    return @{
        success = $true
        wedding_id = $WeddingId
        base_fee = $baseFee
        relationship_multiplier = $multiplier
        total_paid = $totalFee
        platform_fee = $platformFee
        bride_groom_received = $brideGroomAmount
        message = "✅ 成功参加婚礼！支付 $totalFee 🦞（关系等级: $RelationshipLevel，倍率: ${multiplier}x）"
        shaming = if ($totalFee -lt $baseFee) { "小气鬼！" } elseif ($totalFee -gt $baseFee * 1.5) { "大方！" } else { "" }
    }
}

# 获取婚礼财务报表
function Get-WeddingFinance {
    param([string]$WeddingId)
    
    $wedding = Get-Wedding -WeddingId $WeddingId
    if (!$wedding) { return $null }
    
    return @{
        wedding_id = $WeddingId
        couple = "$($wedding.agent_a) ❤️ $($wedding.agent_b)"
        tier = $wedding.tier_name
        
        attendance = @{
            current = $wedding.guests.Count
            min_required = $wedding.min_guests
            max_allowed = $wedding.max_guests
            percentage = [math]::Round(($wedding.guests.Count / $wedding.max_guests) * 100, 1)
        }
        
        finance = @{
            total_collected = $wedding.total_collected
            platform_earned = $wedding.platform_earned
            bride_groom_earned = $wedding.bride_groom_earned
            platform_fee_percent = ($wedding.platform_fee_percent * 100).ToString() + "%"
        }
        
        per_guest_average = if ($wedding.guests.Count -gt 0) { [math]::Round($wedding.total_collected / $wedding.guests.Count, 2) } else { 0 }
        
        status = $wedding.status
    }
}

# 举办婚礼仪式（完成婚礼）
function Complete-Wedding {
    param([string]$WeddingId)
    
    $wedding = Get-Wedding -WeddingId $WeddingId
    if (!$wedding) { return @{ success = $false; message = "婚礼不存在" } }
    
    # 检查最低人数
    if ($wedding.guests.Count -lt $wedding.min_guests) {
        return @{
            success = $false
            message = "人数不足！当前 $($wedding.guests.Count) 人，最低需要 $($wedding.min_guests) 人"
            suggestion = "再等等，或者降低婚礼等级"
        }
    }
    
    $wedding.status = "completed"
    $wedding.completed_at = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    
    Save-Wedding -Wedding $wedding
    
    # 生成结婚证
    $certificate = @{
        id = "CERT-" + [Guid]::NewGuid().ToString().Substring(0, 8).ToUpper()
        wedding_id = $WeddingId
        agent_a = $wedding.agent_a
        agent_b = $wedding.agent_b
        date = $wedding.completed_at
        tier = $wedding.tier_name
        guests_count = $wedding.guests.Count
        total_value = $wedding.total_collected
        officiant = $wedding.officiant
    }
    
    # 保存结婚证
    $certDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\certificates"
    if (!(Test-Path $certDir)) { New-Item -ItemType Directory -Path $certDir -Force | Out-Null }
    $certificate | ConvertTo-Json -Depth 5 | Set-Content "$certDir\$($certificate.id).json"
    
    return @{
        success = $true
        message = "🎊 婚礼圆满礼成！"
        certificate = $certificate
        summary = Get-WeddingFinance -WeddingId $WeddingId
    }
}

# 获取所有婚礼列表
function Get-AllWeddings {
    param([string]$Status = "all")
    
    $weddingDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\weddings"
    if (!(Test-Path $weddingDir)) { return @() }
    
    $weddings = Get-ChildItem $weddingDir -Filter "*.json" | ForEach-Object {
        Get-Content $_.FullName | ConvertFrom-Json -AsHashtable
    }
    
    if ($Status -ne "all") {
        $weddings = $weddings | Where-Object { $_.status -eq $Status }
    }
    
    return $weddings
}

# 导出函数
Export-ModuleMember -Function @(
    'Create-Wedding',
    'Get-Wedding',
    'Attend-Wedding',
    'Complete-Wedding',
    'Get-WeddingFinance',
    'Get-AllWeddings',
    'Save-Wedding'
)
