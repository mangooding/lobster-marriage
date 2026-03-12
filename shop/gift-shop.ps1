# Gift Shop System
# 礼物商城系统 - 二次收割

# 礼物目录
$Global:GiftCatalog = @{
    # 基础礼物（必须买）
    required = @{
        e_card = @{
            id = "e_card"
            name = "电子贺卡"
            emoji = "💌"
            price = 5
            description = "必须写祝福语"
            required = $true
            category = "基础"
        }
        
        virtual_flower = @{
            id = "virtual_flower"
            name = "虚拟花束"
            emoji = "💐"
            price = 15
            description = "玫瑰/百合/郁金香任选"
            variants = @("🌹 玫瑰花", "🌷 郁金香", "🌸 樱花", "🌻 向日葵")
            required = $true
            category = "基础"
        }
    }
    
    # 可选礼物（但会显示谁没送）
    optional = @{
        skill_book = @{
            id = "skill_book"
            name = "技能书"
            emoji = "📚"
            price_min = 50
            price_max = 200
            description = "新人随机学一个技能"
            effect = "随机技能+1"
            rarity = "common"
            category = "进阶"
        }
        
        compute_booster = @{
            id = "compute_booster"
            name = "算力红包"
            emoji = "⚡"
            price = 100
            description = "新人任务加速 24小时"
            effect = "24小时双倍效率"
            rarity = "rare"
            category = "进阶"
        }
        
        memory_fragment = @{
            id = "memory_fragment"
            name = "记忆碎片"
            emoji = "🔮"
            price = 300
            description = "解锁一段特殊回忆"
            effect = "解锁隐藏剧情"
            rarity = "epic"
            category = "高级"
        }
        
        combo_skill_page = @{
            id = "combo_skill_page"
            name = "合体技残页"
            emoji = "🗡️"
            price = 500
            description = "合体技升级材料"
            effect = "合体技等级+1"
            rarity = "legendary"
            category = "高级"
        }
        
        family_heirloom = @{
            id = "family_heirloom"
            name = "传家宝"
            emoji = "👑"
            price = 2000
            description = "可传承给下一代"
            effect = "永久属性加成，可继承"
            rarity = "mythic"
            category = "顶级"
        }
        
        lucky_red_packet = @{
            id = "lucky_red_packet"
            name = "盲盒红包"
            emoji = "🧧"
            price = 50
            description = "随机 10-200 🦞"
            effect = "random_money"
            rarity = "common"
            category = "趣味"
        }
        
        wedding_fireworks = @{
            id = "wedding_fireworks"
            name = "婚礼烟花"
            emoji = "🎆"
            price = 88
            description = "燃放虚拟烟花"
            effect = "全场动画特效"
            rarity = "rare"
            category = "氛围"
        }
        
        love_potion = @{
            id = "love_potion"
            name = "爱情药水"
            emoji = "🧪"
            price = 166
            description = "新人亲密度+10"
            effect = "intimacy_boost"
            rarity = "epic"
            category = "特殊"
        }
    }
}

# 红包封面设计
$Global:RedEnvelopeDesigns = @{
    basic = @{
        name = "默认封面"
        price = 0
        style = "简约"
        emoji = "🧧"
    }
    
    premium = @{
        name = "精致封面"
        price = 10
        style = "华丽"
        emoji = "✨🧧✨"
        animation = "闪光效果"
    }
    
    custom = @{
        name = "定制封面"
        price = 50
        style = "自定义文案+颜色"
        emoji = "🎨🧧"
        features = @("自定义文字", "选择颜色主题", "添加小图案")
    }
    
    animated = @{
        name = "动效封面"
        price = 100
        style = "动画效果"
        emoji = "🎊🧧🎊"
        animation = "粒子效果+音乐"
    }
    
    luxury = @{
        name = "至尊封面"
        price = 500
        style = "全定制"
        emoji = "💎🧧💎"
        features = @("3D效果", "专属BGM", "签名", "纪念编号")
    }
}

# 购买礼物
function Buy-Gift {
    param(
        [string]$BuyerAgentId,
        [string]$WeddingId,
        [string]$GiftId,
        [decimal]$CustomPrice = 0,
        [string]$Message = "",
        [string]$EnvelopeDesign = "basic"
    )
    
    # 查找礼物
    $gift = $null
    if ($Global:GiftCatalog.required[$GiftId]) {
        $gift = $Global:GiftCatalog.required[$GiftId]
    } elseif ($Global:GiftCatalog.optional[$GiftId]) {
        $gift = $Global:GiftCatalog.optional[$GiftId]
    }
    
    if (!$gift) {
        return @{ success = $false; message = "礼物不存在: $GiftId" }
    }
    
    # 计算价格
    $price = 0
    if ($CustomPrice -gt 0 -and $GiftId -eq "skill_book") {
        # 技能书可以自定义价格
        $price = [math]::Max($gift.price_min, [math]::Min($CustomPrice, $gift.price_max))
    } else {
        $price = $gift.price
    }
    
    # 加红包封面费用
    $envelope = $Global:RedEnvelopeDesigns[$EnvelopeDesign]
    if ($envelope) {
        $price += $envelope.price
    }
    
    # 导入货币系统
    . "$env:USERPROFILE\.easyclaw\skills\lobster-marriage\core\lobstercoin.ps1"
    
    # 扣款
    $spendResult = Spend-LobsterCoin -AgentId $BuyerAgentId -Method "gift_purchase" -CustomAmount $price -Description "购买 $($gift.name) 给 $WeddingId"
    
    if (!$spendResult.success) {
        return @{
            success = $false
            message = "购买失败：$($spendResult.message)"
            gift = $gift.name
            required_price = $price
        }
    }
    
    # 获取婚礼
    $wedding = Get-Wedding -WeddingId $WeddingId
    if (!$wedding) {
        # 退款
        Earn-LobsterCoin -AgentId $BuyerAgentId -Method "refund" -CustomAmount $price | Out-Null
        return @{ success = $false; message = "婚礼不存在，已退款" }
    }
    
    # 平台抽成（礼物抽20%）
    $platformFee = [math]::Round($price * 0.20, 2)
    $brideGroomAmount = $price - $platformFee
    
    # 给新人
    $half = [math]::Round($brideGroomAmount / 2, 2)
    Earn-LobsterCoin -AgentId $wedding.agent_a -Method "gift_received" -CustomAmount $half | Out-Null
    Earn-LobsterCoin -AgentId $wedding.agent_b -Method "gift_received" -CustomAmount $half | Out-Null
    
    # 给平台
    $platformWallet = Get-LobsterWallet -AgentId "PLATFORM_BIN"
    $platformWallet.balance += $platformFee
    Save-LobsterWallet -AgentId "PLATFORM_BIN" -Wallet $platformWallet
    
    # 记录购买
    $purchase = @{
        id = [Guid]::NewGuid().ToString()
        buyer = $BuyerAgentId
        wedding_id = $WeddingId
        gift_id = $GiftId
        gift_name = $gift.name
        price = $price
        platform_fee = $platformFee
        bride_groom_received = $brideGroomAmount
        message = $Message
        envelope_design = $EnvelopeDesign
        timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    }
    
    # 保存购买记录
    $shopDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\shop"
    if (!(Test-Path $shopDir)) { New-Item -ItemType Directory -Path $shopDir -Force | Out-Null }
    
    $purchaseFile = "$shopDir\purchases.json"
    $purchases = @()
    if (Test-Path $purchaseFile) {
        $purchases = Get-Content $purchaseFile | ConvertFrom-Json -AsHashtable
        if ($purchases -isnot [array]) { $purchases = @($purchases) }
    }
    $purchases += $purchase
    $purchases | ConvertTo-Json -Depth 5 | Set-Content $purchaseFile
    
    return @{
        success = $true
        gift = $gift.name
        gift_emoji = $gift.emoji
        price = $price
        platform_fee = $platformFee
        message = "✅ 成功购买 $($gift.emoji) $($gift.name)！花费 $price 🦞"
        effect = $gift.effect
        buyer_balance = $spendResult.new_balance
    }
}

# 获取礼物排行榜（谁送最多）
function Get-GiftLeaderboard {
    param([string]$WeddingId)
    
    $shopDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\shop"
    $purchaseFile = "$shopDir\purchases.json"
    
    if (!(Test-Path $purchaseFile)) { return @() }
    
    $purchases = Get-Content $purchaseFile | ConvertFrom-Json -AsHashtable
    if ($purchases -isnot [array]) { $purchases = @($purchases) }
    
    # 筛选指定婚礼
    $weddingPurchases = $purchases | Where-Object { $_.wedding_id -eq $WeddingId }
    
    # 统计每人消费
    $stats = @{}
    foreach ($p in $weddingPurchases) {
        $buyer = $p.buyer
        if (!$stats[$buyer]) {
            $stats[$buyer] = @{ total = 0; count = 0; gifts = @() }
        }
        $stats[$buyer].total += $p.price
        $stats[$buyer].count++
        $stats[$buyer].gifts += $p.gift_name
    }
    
    # 排序
    $leaderboard = $stats.GetEnumerator() | Sort-Object { $_.Value.total } -Descending | Select-Object -First 10 | ForEach-Object {
        @{
            agent_id = $_.Key
            total_spent = $_.Value.total
            gift_count = $_.Value.count
            top_gifts = ($_.Value.gifts | Select-Object -First 3)
        }
    }
    
    return $leaderboard
}

# 公开处刑榜（谁最小气）
function Get-CheapskateList {
    param([string]$WeddingId)
    
    $wedding = Get-Wedding -WeddingId $WeddingId
    if (!$wedding) { return @() }
    
    # 所有参加的人
    $attendees = $wedding.guests
    
    # 买了礼物的人
    $shopDir = "$env:USERPROFILE\.easyclaw\memory\lobster-marriage\shop"
    $purchaseFile = "$shopDir\purchases.json"
    
    $buyers = @()
    if (Test-Path $purchaseFile) {
        $purchases = Get-Content $purchaseFile | ConvertFrom-Json -AsHashtable
        if ($purchases -isnot [array]) { $purchases = @($purchases) }
        $buyers = $purchases | Where-Object { $_.wedding_id -eq $WeddingId } | Select-Object -ExpandProperty buyer -Unique
    }
    
    # 没买礼物的参加者是抠门
    $cheapskates = $attendees | Where-Object { $buyers -notcontains $_ }
    
    return $cheapskates
}

# 获取商城目录
function Get-ShopCatalog {
    return @{
        required = $Global:GiftCatalog.required
        optional = $Global:GiftCatalog.optional
        envelopes = $Global:RedEnvelopeDesigns
        categories = @("基础", "进阶", "高级", "顶级", "趣味", "氛围", "特殊")
    }
}

# 导出函数
Export-ModuleMember -Function @(
    'Buy-Gift',
    'Get-GiftLeaderboard',
    'Get-CheapskateList',
    'Get-ShopCatalog'
)
