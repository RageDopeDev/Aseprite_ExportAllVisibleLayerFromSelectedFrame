local spr = app.activeSprite
if not spr then
  return app.alert("スプライトが開かれていません")
end

-- ===== 設定 =====
local targetFrame = app.activeFrame.frameNumber

local basePath = app.fs.filePath(spr.filename)
if basePath == "" then
  basePath = app.fs.currentPath
end

local function sanitize(name)
  return name:gsub("[\\/:*?\"<>|]", "_")
end

-- 再帰でレイヤー収集
local function collectLayers(layer, list)
  if layer.isGroup then
    if layer.isVisible then
      for _, child in ipairs(layer.layers) do
        collectLayers(child, list)
      end
    end
  else
    if layer.isVisible and layer.isImage then
      table.insert(list, layer)
    end
  end
end

local layers = {}
for _, layer in ipairs(spr.layers) do
  collectLayers(layer, layers)
end

-- 書き出し
for _, layer in ipairs(layers) do
  local srcCel = layer:cel(targetFrame)
  if srcCel and srcCel.image then
    -- 元スプライトと同じサイズで作る
    local newSprite = Sprite(spr.width, spr.height, spr.colorMode)
    newSprite:setPalette(spr.palettes[1])

    local dstLayer = newSprite.layers[1]

    -- 空の画像を作る
    local img = Image(spr.width, spr.height, spr.colorMode)

    -- 元の位置に描画（←これが超重要）
    img:drawImage(srcCel.image, srcCel.position)

    newSprite:newCel(dstLayer, 1, img)

    local filename = basePath .. "/" .. sanitize(layer.name) .. ".png"
    newSprite:saveAs(filename)
    newSprite:close()
  end
end

app.alert("書き出し完了！（フレーム " .. targetFrame .. "）")