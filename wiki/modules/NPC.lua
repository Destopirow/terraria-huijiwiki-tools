local p = {}
local data = require('Module:Terraria/Data')
local names = require('Module:Terraria/Name')
local format = require('Module:Terraria/Format')

-- 旧版 {{NPC信息框}} 与 {{NPC信息框PC}} 的手填参数。传入实体资料后这些信息应以 Data 为准，
-- 编辑者需要知道哪些旧参数还没清掉。
local oldParameters = {
    ['名称'] = true, ['英文名'] = true, ['英文'] = true, ['内部名'] = true,
    ['ID'] = true, ['种类'] = true, ['类型'] = true, ['伤害'] = true, ['防御力'] = true,
    ['生命值'] = true, ['生命'] = true, ['击退抗性'] = true, ['击退'] = true,
    ['稀有度'] = true, ['价值'] = true, ['掉落'] = true, ['掉落物'] = true,
    ['AI'] = true, ['宽度'] = true, ['高度'] = true, ['体型'] = true,
}

local function clean(value)
    return type(value) == 'string' and mw.text.trim(value) or ''
end

local function add(rows, label, text)
    if text ~= nil then rows[#rows + 1] = {label, tostring(text)} end
end

local function yesNo(value)
    if type(value) == 'boolean' then return value and '是' or '否' end
end

-- 击退抗性是乘数：源码 Terraria.NPC.StrikeNPC_Inner 先算 knockBack * knockBackResist，
-- 再把超出部分按四段软上限削减。0 表示完全不被击退，1 表示不削减。
local function resistivity(value)
    if type(value) ~= 'number' then return nil end
    if value <= 0 then return '0（不被击退）' end
    local percent = math.floor(value * 100 + 0.5)
    return tostring(value) .. '（' .. percent .. '%，1 为不削减）'
end

function p.model(record)
    local attr = record.attributes
    local rows = {}
    add(rows, '英文名', names.label(record, 'en'))
    add(rows, '内部名', record.internalName)
    add(rows, 'ID', record.numericId)
    if type(attr.width) == 'number' and type(attr.height) == 'number' then
        add(rows, '尺寸', attr.width .. ' × ' .. attr.height .. ' 像素')
    end
    if type(attr.aiStyle) == 'number' then add(rows, 'AI 类型编号', attr.aiStyle) end
    if type(attr.lifeMax) == 'number' then add(rows, '生命值', attr.lifeMax) end
    if type(attr.defense) == 'number' then add(rows, '防御力', attr.defense) end
    -- 玩家碰撞只计算会造成伤害的非友方 NPC。仍显示确凿的零值。
    if type(attr.damage) == 'number' and (attr.damage == 0 or attr.friendly == false) then
        add(rows, '接触伤害', attr.damage)
    end
    add(rows, '击退抗性', resistivity(attr.knockBackResist))
    if type(attr.value) == 'number' then
        -- 数值是掉钱的基数，不是固定金额：Terraria.NPC.NPCLoot_DropMoney 会在此基础上叠随机系数。
        add(rows, '掉落金钱基数', attr.value > 0 and format.money(attr.value) or '无（不掉落）')
    end
    if type(attr.npcSlots) == 'number' then add(rows, 'NPC 槽位占用', attr.npcSlots) end
    if type(attr.rarity) == 'number' then add(rows, '稀有度编号', attr.rarity) end
    if type(attr.scale) == 'number' and attr.scale ~= 1 then
        add(rows, '体型倍率', tostring(attr.scale) .. ' 倍')
    end
    if type(attr.alpha) == 'number' and attr.alpha ~= 0 then add(rows, '透明值', attr.alpha) end
    add(rows, 'Boss', yesNo(attr.boss))
    add(rows, '城镇 NPC', yesNo(attr.townNPC))
    add(rows, '友方', yesNo(attr.friendly))
    add(rows, '无视重力', yesNo(attr.noGravity))
    add(rows, '可穿墙', yesNo(attr.noTileCollide))
    add(rows, '免疫岩浆', yesNo(attr.lavaImmune))
    if type(attr.catchItem) == 'number' and attr.catchItem > 0 then
        add(rows, '捕捉产物物品 ID', attr.catchItem)
    end
    return names.label(record, 'zh-Hans'), rows
end

-- 灰机的暗色主题会改变继承的文字颜色。信息框原有底色保留，文字与底色一起指定。
local headerStyle = 'color: #202122; background-color: #eaecf0'
local valueStyle = 'color: #202122; background-color: #ff9d6f'

function p.infobox(frame)
    local parent = frame:getParent()
    local args = parent and parent.args or frame.args
    local record, err = data.npc(clean(args['实体']))
    if not record then
        return tostring(mw.html.create('strong'):addClass('error'):wikitext(mw.text.nowiki(err)))
    end
    local title, rows = p.model(record)
    local wrap = mw.html.create('div')
    local tableNode = wrap:tag('table'):addClass('infobox'):addClass('wikitable')
        :attr('style', 'max-width: 100%; overflow-wrap: anywhere')
    local image = clean(args['图片'])
    if image ~= '' then
        tableNode:tag('tr'):tag('td'):attr('colspan', '2'):addClass('infobox-image'):wikitext(image)
    end
    tableNode:tag('caption'):attr('style', headerStyle):wikitext(mw.text.nowiki(title))
    for _, row in ipairs(rows) do
        local tr = tableNode:tag('tr')
        tr:tag('th'):attr('scope', 'row'):attr('style', headerStyle):wikitext(row[1])
        tr:tag('td'):attr('style', valueStyle):wikitext(mw.text.nowiki(row[2]))
    end
    local duplicates = {}
    for label in pairs(oldParameters) do
        if clean(args[label]) ~= '' then duplicates[#duplicates + 1] = label end
    end
    table.sort(duplicates)
    if #duplicates > 0 then
        wrap:tag('p'):addClass('error'):wikitext(mw.text.nowiki(
            '当前使用 Data 实体资料。请核对并处理这些旧信息框参数：' .. table.concat(duplicates, '、')))
    end
    return tostring(wrap)
end

return p
