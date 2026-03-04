--[[
 _______   __     _______  ___       ___      ___   _______  _____  ___   ____  ____  
|   _  "\ |" \   /"     "||"  |     |"  \    /"  | /"     "|(\"   \|"  \ ("  _||_ " | 
(. |_)  :)||  | (: ______)||  |      \   \  //   |(: ______)|.\\   \    ||   (  ) : | 
|:     \/ |:  |  \/    |  |:  |      /\\  \/.    | \/    |  |: \.   \\  |(:  |  | . ) 
(|  _  \\ |.  |  // ___)_  \  |___  |: \.        | // ___)_ |.  \    \. | \\ \__/ //  
|: |_)  :)/\  |\(:      "|( \_|:  \ |.  \    /:  |(:      "||    \    \ | /\\ __ //\  
(_______/(__\_|_)\_______) \_______)|___|\__/|___| \_______) \___|\____\)(__________) 
                                                                                      
--]]

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")
local UIS = UserInputService -- Compatibility

-- Prevenção de duplicatas (útil caso execute o script várias vezes)
if CoreGui:FindFirstChild("BaseMenu") then
    CoreGui.BaseMenu:Destroy()
end

-- 1. ScreenGui Principal
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BaseMenu"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- TWEEN INFO: Definição Global de animação usada tanto pra abrir quanto pra fechar
local tweenInfo = TweenInfo.new(
    0.75,
    Enum.EasingStyle.Quint,
    Enum.EasingDirection.Out
)

-- 2. Janela Principal (Container centralizado)
local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Parent = ScreenGui
MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
MainWindow.Size = UDim2.new(0, 900, 0, 560) -- Um pouco maior que 800x500
-- Posição inicial fora da tela (na lateral esquerda) para a animação
MainWindow.Position = UDim2.new(-0.5, 0, 0.5, 0)
MainWindow.BackgroundColor3 = Color3.fromRGB(0, 0, 0) -- O mais preto possível
MainWindow.BackgroundTransparency = 0.05 -- Quase 100% sólido (muito pouco transparente)
MainWindow.BorderSizePixel = 0
MainWindow.ClipsDescendants = false -- MUDADO PARA FALSE para não cortar a logo se ela sair da janela
MainWindow.Active = true -- Faz o menu ser um objeto "sólido", impedindo que cliques o atravessem pro jogo.

-- Bordas arredondadas e cantos suaves (Janela Principal)
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16) -- Cantos mais arredondados
MainCorner.Parent = MainWindow

local MainScale = Instance.new("UIScale")
MainScale.Parent = MainWindow
MainScale.Scale = 1

-- ==========================================
-- BOTÃO FLUTUANTE (MOBILE / MINIMIZAR)
-- ==========================================
local FloatingToggle = Instance.new("ImageButton")
FloatingToggle.Name = "FloatingToggle"
FloatingToggle.Parent = ScreenGui
FloatingToggle.BackgroundTransparency = 1
FloatingToggle.Position = UDim2.new(0, 50, 0, 50) -- Position initial
FloatingToggle.Size = UDim2.new(0, 90, 0, 90)
FloatingToggle.Image = "rbxassetid://139016077745645"
FloatingToggle.ScaleType = Enum.ScaleType.Fit
FloatingToggle.Visible = false -- Fica invisível quando o menu tá aberto

-- Lógica de arrastar (Drag) do botão flutuante
local draggingToggle = false
local dragToggleInput, dragToggleStart, startTogglePos

FloatingToggle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingToggle = true
        dragToggleStart = input.Position
        startTogglePos = FloatingToggle.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                draggingToggle = false
            end
        end)
    end
end)

FloatingToggle.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragToggleInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragToggleInput and draggingToggle then
        local delta = input.Position - dragToggleStart
        FloatingToggle.Position = UDim2.new(startTogglePos.X.Scale, startTogglePos.X.Offset + delta.X, startTogglePos.Y.Scale, startTogglePos.Y.Offset + delta.Y)
    end
end)


-- 3. Logo Superior Esquerdo (Imagem)
local TitleLogo = Instance.new("ImageLabel")
TitleLogo.Name = "BielMenu"
TitleLogo.Parent = MainWindow
TitleLogo.BackgroundTransparency = 1 -- Fundo transparente
TitleLogo.Position = UDim2.new(0, -110, 0, -20) -- Ajustado Y logo maior
TitleLogo.Size = UDim2.new(0, 500, 0, 130) -- Tamanho maior da logo
TitleLogo.Image = "rbxassetid://139016077745645" -- COLOQUE O ID DA SUA IMAGEM DO ROBLOX AQUI
TitleLogo.ScaleType = Enum.ScaleType.Fit -- Mantém a imagem inteira dentro do tamanho visível sem distorcer

-- 4. Menu Lateral Esquerdo (Categorias - GREEN AREA)
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Parent = MainWindow
Sidebar.BackgroundTransparency = 1
Sidebar.Position = UDim2.new(0, 15, 0, 100) -- Movido de volta um pouco pra esquerda como pedido na print pra dar espaço ao Content
Sidebar.Size = UDim2.new(0, 70, 1, -120)

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Parent = Sidebar
SidebarLayout.FillDirection = Enum.FillDirection.Vertical
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 25) -- Espaçamento um pouco maior entre as imagens gigantes

-- 4.2 Perfil do Jogador (Topo Central)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local ProfileContainer = Instance.new("Frame")
ProfileContainer.Name = "UserProfile"
ProfileContainer.Parent = MainWindow
ProfileContainer.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ProfileContainer.BackgroundTransparency = 0.5
ProfileContainer.BorderSizePixel = 0
ProfileContainer.AnchorPoint = Vector2.new(0.5, 0)
ProfileContainer.Position = UDim2.new(0.5, -40, 0, 15) -- Centralizado no topo (um pouco puxado pra esquerda pra equilibrar visualmente com os botões direito)
ProfileContainer.Size = UDim2.new(0, 180, 0, 44)

local ProfileCorner = Instance.new("UICorner")
ProfileCorner.CornerRadius = UDim.new(0, 22) -- Bem redondo (Metade da altura 44)
ProfileCorner.Parent = ProfileContainer

local ProfileStroke = Instance.new("UIStroke")
ProfileStroke.Parent = ProfileContainer
ProfileStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ProfileStroke.Color = Color3.fromRGB(40, 130, 255) -- Azul do tema
ProfileStroke.Thickness = 1
ProfileStroke.Transparency = 0.3 -- Contorno suave


-- Foto de Perfil Redonda
local AvatarImage = Instance.new("ImageLabel")
AvatarImage.Name = "Avatar"
AvatarImage.Parent = ProfileContainer
AvatarImage.BackgroundColor3 = Color3.fromRGB(30, 30, 30) -- Fundo escuro enquanto carrega
AvatarImage.Position = UDim2.new(0, 0, 0.5, -18)
AvatarImage.Size = UDim2.new(0, 36, 0, 36)
if LocalPlayer then
    -- Pega a foto do rosto do jogador em resolução 150x150
    AvatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
end

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0) -- 100% arredondado (Círculo perfeito)
AvatarCorner.Parent = AvatarImage

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Parent = AvatarImage
AvatarStroke.Color = Color3.fromRGB(60, 60, 60)
AvatarStroke.Thickness = 1

-- Display Name (Nome principal maior)
local DisplayNameText = Instance.new("TextLabel")
DisplayNameText.Name = "DisplayName"
DisplayNameText.Parent = ProfileContainer
DisplayNameText.BackgroundTransparency = 1
DisplayNameText.Position = UDim2.new(0, 48, 0, 6)
DisplayNameText.Size = UDim2.new(1, -48, 0, 16)
DisplayNameText.Font = Enum.Font.GothamBold
DisplayNameText.Text = LocalPlayer and LocalPlayer.DisplayName or "Guest"
DisplayNameText.TextColor3 = Color3.fromRGB(245, 245, 245)
DisplayNameText.TextSize = 15
DisplayNameText.TextXAlignment = Enum.TextXAlignment.Left

-- Username (@nick original)
local UsernameText = Instance.new("TextLabel")
UsernameText.Name = "Username"
UsernameText.Parent = ProfileContainer
UsernameText.BackgroundTransparency = 1
UsernameText.Position = UDim2.new(0, 48, 0, 22)
UsernameText.Size = UDim2.new(1, -48, 0, 14)
UsernameText.Font = Enum.Font.Gotham
UsernameText.Text = LocalPlayer and ("@" .. LocalPlayer.Name) or "@guest"
UsernameText.TextColor3 = Color3.fromRGB(150, 150, 150) -- Textinho cinza secundário
UsernameText.TextSize = 12
UsernameText.TextXAlignment = Enum.TextXAlignment.Left

-- 4.5 Área de Conteúdo Central (RED AREA)
local MainContent = Instance.new("Frame")
MainContent.Name = "MainContent"
MainContent.Parent = MainWindow
MainContent.Position = UDim2.new(0, 95, 0, 80) -- Inicia depois do Sidebar, bem alinhado
MainContent.Size = UDim2.new(1, -115, 1, -100)
MainContent.BackgroundColor3 = Color3.fromRGB(15, 15, 15) -- Cinza bem escuro quase preto pra diferenciar sutilmente
MainContent.BackgroundTransparency = 0 -- Solido o suficiente pra criar a separação visual
MainContent.BorderSizePixel = 0
MainContent.ClipsDescendants = true -- Coisas dentro da tab não vazam pra fora

local ContentCorner = Instance.new("UICorner")
ContentCorner.CornerRadius = UDim.new(0, 12)
ContentCorner.Parent = MainContent

local ContentStroke = Instance.new("UIStroke")
ContentStroke.Parent = MainContent
ContentStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ContentStroke.Thickness = 1
ContentStroke.Color = Color3.fromRGB(30, 30, 30) -- Bordazinha cinza muito sutil igual o DN do fundo
ContentStroke.Transparency = 0.5


-- O título da categoria principal que aparece em cima da área de conteúdo (Subiu para ficar dentro da RED AREA)
local CurrentCategoryTitle = Instance.new("TextLabel")
CurrentCategoryTitle.Name = "CategoryTitle"
CurrentCategoryTitle.Parent = MainContent -- Agora ele vive dentro do panel
CurrentCategoryTitle.BackgroundTransparency = 1
CurrentCategoryTitle.Position = UDim2.new(0, 20, 0, 15) -- Fica no topo esquerdo da div
CurrentCategoryTitle.Size = UDim2.new(0, 300, 0, 30)
CurrentCategoryTitle.Font = Enum.Font.GothamBold
CurrentCategoryTitle.Text = ""
CurrentCategoryTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
CurrentCategoryTitle.TextSize = 16 
CurrentCategoryTitle.TextXAlignment = Enum.TextXAlignment.Left

local categories = {}

local activeTitleTween = nil

-- Função de gerador de botões da barra lateral
local function createCategoryBtn(id, name, iconAsset, isFirst)
    local BtnContainer = Instance.new("TextButton") -- Botão invisível do tamanho certo pra caber o hover todo do mouse
    BtnContainer.Name = "Cat_" .. id
    BtnContainer.Parent = Sidebar
    BtnContainer.BackgroundTransparency = 1
    BtnContainer.Size = UDim2.new(1, 0, 0, 36) -- Aumentado o container pra caber o icone maior
    BtnContainer.Text = ""
    
    local IconBtn = Instance.new("ImageLabel")
    IconBtn.Name = "Icon"
    IconBtn.Parent = BtnContainer
    IconBtn.BackgroundTransparency = 1
    IconBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    IconBtn.Position = UDim2.new(0.5, 0, 0.5, 0)
    IconBtn.Size = UDim2.new(0, 28, 0, 28) -- Imagens BEM Maiores (era 22)
    IconBtn.Image = iconAsset
    IconBtn.ImageColor3 = isFirst and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 120, 120)
    IconBtn.ScaleType = Enum.ScaleType.Fit
    
    -- A "pequena linha" indicadora animada que escala
    local Indicator = Instance.new("Frame")
    Indicator.Name = "Indicator"
    Indicator.Parent = BtnContainer
    Indicator.AnchorPoint = Vector2.new(0, 0.5)
    Indicator.Position = UDim2.new(0, 5, 0.5, 0)
    -- Ela inicia ZERADA em tamanho Y se não for a primeira
    Indicator.Size = isFirst and UDim2.new(0, 3, 0, 28) or UDim2.new(0, 3, 0, 0)
    Indicator.BackgroundColor3 = Color3.fromRGB(40, 130, 255) -- Cor Azul do tema
    Indicator.BorderSizePixel = 0
    Indicator.BackgroundTransparency = isFirst and 0 or 1
    local IndCorner = Instance.new("UICorner")
    IndCorner.CornerRadius = UDim.new(1, 0)
    IndCorner.Parent = Indicator
    
    -- Criando a Página dessa Categoria
    local PageFrame = Instance.new("ScrollingFrame")
    PageFrame.Name = "Page_" .. id
    PageFrame.Parent = MainContent
    PageFrame.BackgroundTransparency = 1
    PageFrame.Position = UDim2.new(0, 0, 0, 50) -- Fica abaixo do titulo
    PageFrame.Size = UDim2.new(1, 0, 1, -50)
    PageFrame.ScrollBarThickness = 2
    PageFrame.Visible = isFirst
    PageFrame.BorderSizePixel = 0
    PageFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    local PageLayout = Instance.new("UIListLayout")
    PageLayout.Parent = PageFrame
    PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PageLayout.Padding = UDim.new(0, 8)
    PageLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    
    local PagePad = Instance.new("UIPadding")
    PagePad.Parent = PageFrame
    PagePad.PaddingTop = UDim.new(0, 5)
    PagePad.PaddingBottom = UDim.new(0, 15)

    -- Auto-resize canvas
    PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        PageFrame.CanvasSize = UDim2.new(0, 0, 0, PageLayout.AbsoluteContentSize.Y + 20)
    end)
    
    table.insert(categories, {Btn = BtnContainer, Icon = IconBtn, Indicator = Indicator, Name = name, Page = PageFrame})
    
    local function selectCategory()
        -- Se já tiver clicado nessa não faz a animação do titulo de novo
        if BtnContainer:GetAttribute("Selected") then return end
        
        for _, cat in ipairs(categories) do
            cat.Btn:SetAttribute("Selected", false)
            cat.Page.Visible = false
            TweenService:Create(cat.Indicator, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 3, 0, 0), BackgroundTransparency = 1}):Play()
            TweenService:Create(cat.Icon, TweenInfo.new(0.2), {ImageColor3 = Color3.fromRGB(120, 120, 120)}):Play()
        end
        BtnContainer:SetAttribute("Selected", true)
        PageFrame.Visible = true
        
        -- Anima a barrinha subindo magicamente do meio
        TweenService:Create(Indicator, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 3, 0, 28), BackgroundTransparency = 0}):Play()
        TweenService:Create(IconBtn, TweenInfo.new(0.2), {ImageColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        
        -- Cancela animação anterior do titulo pra não bugar se clicar muito rápido (Bug Fixado)
        if activeTitleTween then activeTitleTween:Cancel() end
        
        -- Animação do nome aparecendo no titulo indo de baixo pra cima no painel
        CurrentCategoryTitle.TextTransparency = 1
        CurrentCategoryTitle.Position = UDim2.new(0, 15, 0, 20) -- Inicia um pouco deslocado e transparente
        CurrentCategoryTitle.Text = name:upper()
        
        activeTitleTween = TweenService:Create(CurrentCategoryTitle, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {TextTransparency = 0, Position = UDim2.new(0, 20, 0, 15)})
        activeTitleTween:Play()
    end
    
    BtnContainer:SetAttribute("Selected", isFirst)
    BtnContainer.MouseButton1Click:Connect(selectCategory)
    
    -- Animação do Hover crescer pela metade e clarear o botao
    BtnContainer.MouseEnter:Connect(function()
        if not BtnContainer:GetAttribute("Selected") then
            TweenService:Create(Indicator, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 3, 0, 10), BackgroundTransparency = 0.5}):Play()
            TweenService:Create(IconBtn, TweenInfo.new(0.2), {ImageColor3 = Color3.fromRGB(180, 180, 180)}):Play()
        end
    end)
    BtnContainer.MouseLeave:Connect(function()
        if not BtnContainer:GetAttribute("Selected") then
            TweenService:Create(Indicator, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 3, 0, 0), BackgroundTransparency = 1}):Play()
            TweenService:Create(IconBtn, TweenInfo.new(0.2), {ImageColor3 = Color3.fromRGB(120, 120, 120)}):Play()
        end
    end)
    
    if isFirst then
        CurrentCategoryTitle.Text = name:upper()
        CurrentCategoryTitle.TextTransparency = 0
    end
    
    return PageFrame
end

-- Renderizando as Categorias (Agora usando a lógica correta)
local PageAim = createCategoryBtn("Aim", "Aim", "rbxassetid://137789495162001", true)
local PageExploits = createCategoryBtn("Exploits", "Exploits", "rbxassetid://92375240810578", false) 
local PageTroll = createCategoryBtn("Troll", "Troll", "rbxassetid://140268333885940", false) 
local PageUsers = createCategoryBtn("Users", "Jogadores", "rbxassetid://125846454140663", false) -- Icone de grupo

-- ==========================================
-- UI BUILDERS PARA O CONTEÚDO
-- ==========================================
local ThemeColor = Color3.fromRGB(40, 130, 255)

local function createHeaderTag(parent, title, iconId)
    local Wrapper = Instance.new("Frame")
    Wrapper.Parent = parent
    Wrapper.BackgroundTransparency = 1
    Wrapper.Size = UDim2.new(1, -20, 0, 30)

    local Header = Instance.new("Frame")
    Header.Parent = Wrapper
    Header.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    Header.Position = UDim2.new(0, 10, 0, 0)
    
    local HCorner = Instance.new("UICorner")
    HCorner.CornerRadius = UDim.new(0, 6)
    HCorner.Parent = Header
    local HStroke = Instance.new("UIStroke")
    HStroke.Parent = Header
    HStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    HStroke.Color = ThemeColor
    HStroke.Thickness = 1
    HStroke.Transparency = 0.3
    
    local Icon = Instance.new("ImageLabel")
    Icon.Parent = Header
    Icon.BackgroundTransparency = 1
    Icon.Position = UDim2.new(0, 8, 0.5, -8)
    Icon.Size = UDim2.new(0, 16, 0, 16)
    Icon.Image = iconId
    Icon.ImageColor3 = ThemeColor
    
    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Parent = Header
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.new(0, 30, 0, 0)
    TitleLbl.Size = UDim2.new(0, 100, 1, 0) -- Auto calc em breve
    TitleLbl.Font = Enum.Font.GothamBold
    TitleLbl.Text = title
    TitleLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    TitleLbl.TextSize = 13
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Ajuste dinâmico do tamanho do texto seguro com TextService
    local textBounds = game:GetService("TextService"):GetTextSize(title, 13, Enum.Font.GothamBold, Vector2.new(1000, 30))
    TitleLbl.Size = UDim2.new(0, textBounds.X + 5, 1, 0)
    Header.Size = UDim2.new(0, 30 + textBounds.X + 15, 0, 26)
end

local function createContentBox(parent)
    local Box = Instance.new("Frame")
    Box.Parent = parent
    Box.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Box.Size = UDim2.new(1, -20, 0, 0)
    Box.Position = UDim2.new(0, 10, 0, 0)
    Box.BackgroundTransparency = 0.5
    local BCorner = Instance.new("UICorner")
    BCorner.CornerRadius = UDim.new(0, 6)
    BCorner.Parent = Box
    local BStroke = Instance.new("UIStroke")
    BStroke.Parent = Box
    BStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    BStroke.Color = Color3.fromRGB(40, 40, 40)
    
    local Layout = Instance.new("UIListLayout")
    Layout.Parent = Box
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Box.Size = UDim2.new(1, -20, 0, Layout.AbsoluteContentSize.Y)
    end)
    return Box
end

local function createToggleFeature(parent, title, hasConfig, configCallback, toggleCallback, customIcon)
    local Feature = Instance.new("Frame")
    Feature.Parent = parent
    Feature.BackgroundTransparency = 1
    Feature.Size = UDim2.new(1, 0, 0, 40)
    
    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Parent = Feature
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.new(0, 15, 0, 0)
    TitleLbl.Size = UDim2.new(0, 150, 1, 0)
    TitleLbl.Font = Enum.Font.GothamMedium
    TitleLbl.Text = title
    TitleLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    TitleLbl.TextSize = 14
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Checkbox Custom
    local CheckBtn = Instance.new("TextButton")
    CheckBtn.Parent = Feature
    CheckBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    CheckBtn.AnchorPoint = Vector2.new(1, 0.5)
    CheckBtn.Position = UDim2.new(1, -15, 0.5, 0)
    CheckBtn.Size = UDim2.new(0, 22, 0, 22)
    CheckBtn.Text = ""
    local CCorner = Instance.new("UICorner")
    CCorner.CornerRadius = UDim.new(0, 4)
    CCorner.Parent = CheckBtn
    local CStroke = Instance.new("UIStroke")
    CStroke.Parent = CheckBtn
    CStroke.Color = Color3.fromRGB(60, 60, 60)
    CStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    local CheckFill = Instance.new("Frame")
    CheckFill.Parent = CheckBtn
    CheckFill.AnchorPoint = Vector2.new(0.5, 0.5)
    CheckFill.Position = UDim2.new(0.5, 0, 0.5, 0)
    CheckFill.Size = UDim2.new(0, 0, 0, 0)
    CheckFill.BackgroundColor3 = ThemeColor
    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(0, 3)
    FillCorner.Parent = CheckFill
    
    local state = false
    CheckBtn.MouseButton1Click:Connect(function()
        state = not state
        if state then
            TweenService:Create(CheckFill, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(1, -6, 1, -6)}):Play()
            TweenService:Create(CStroke, TweenInfo.new(0.2), {Color = ThemeColor}):Play()
            TweenService:Create(TitleLbl, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        else
            TweenService:Create(CheckFill, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 0, 0, 0)}):Play()
            TweenService:Create(CStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(60, 60, 60)}):Play()
            TweenService:Create(TitleLbl, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(200, 200, 200)}):Play()
        end
        if toggleCallback then toggleCallback(state) end
    end)
    
    if hasConfig then
        local ConfigIcon = Instance.new("ImageButton")
        ConfigIcon.Parent = Feature
        ConfigIcon.BackgroundTransparency = 1
        ConfigIcon.AnchorPoint = Vector2.new(1, 0.5)
        ConfigIcon.Position = UDim2.new(1, -50, 0.5, 0) -- Fica à esquerda do checkbox
        ConfigIcon.Size = UDim2.new(0, 20, 0, 20)
        local iconAsset = customIcon and ("rbxthumb://type=Asset&id="..customIcon.."&w=150&h=150") or "rbxthumb://type=Asset&id=98930247792933&w=150&h=150"
        ConfigIcon.Image = iconAsset
        ConfigIcon.ImageColor3 = Color3.fromRGB(180, 180, 180) -- Mais visivel contra o fundo escuro
        
        ConfigIcon.MouseEnter:Connect(function()
            TweenService:Create(ConfigIcon, TweenInfo.new(0.2), {ImageColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end)
        ConfigIcon.MouseLeave:Connect(function()
            TweenService:Create(ConfigIcon, TweenInfo.new(0.2), {ImageColor3 = Color3.fromRGB(150, 150, 150)}):Play()
        end)
        ConfigIcon.MouseButton1Click:Connect(function()
            if configCallback then configCallback() end
        end)
    end
end

-- ==========================================
-- SISTEMA DE SLIDER CUSTOMIZAVEL
-- ==========================================
local function createSliderFeature(parent, title, min, max, default, callback)
    local Wrapper = Instance.new("Frame", parent)
    Wrapper.BackgroundTransparency = 1
    Wrapper.Size = UDim2.new(1, 0, 0, 45)
    
    local TitleLbl = Instance.new("TextLabel", Wrapper)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.new(0, 15, 0, 0)
    TitleLbl.Size = UDim2.new(1, -30, 0, 20)
    TitleLbl.Font = Enum.Font.Gotham
    TitleLbl.Text = title
    TitleLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    TitleLbl.TextSize = 13
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local ValueLbl = Instance.new("TextLabel", Wrapper)
    ValueLbl.BackgroundTransparency = 1
    ValueLbl.Position = UDim2.new(0, 15, 0, 0)
    ValueLbl.Size = UDim2.new(1, -30, 0, 20)
    ValueLbl.Font = Enum.Font.GothamBold
    ValueLbl.Text = tostring(default)
    ValueLbl.TextColor3 = ThemeColor
    ValueLbl.TextSize = 13
    ValueLbl.TextXAlignment = Enum.TextXAlignment.Right
    
    local SliderBg = Instance.new("Frame", Wrapper)
    SliderBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    SliderBg.Position = UDim2.new(0, 15, 0, 25)
    SliderBg.Size = UDim2.new(1, -30, 0, 6)
    Instance.new("UICorner", SliderBg).CornerRadius = UDim.new(1, 0)
    
    local SliderFill = Instance.new("Frame", SliderBg)
    SliderFill.BackgroundColor3 = ThemeColor
    local pct = math.clamp((default - min) / (max - min), 0, 1)
    SliderFill.Size = UDim2.new(pct, 0, 1, 0)
    Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)
    
    local Knob = Instance.new("Frame", SliderFill)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.AnchorPoint = Vector2.new(0.5, 0.5)
    Knob.Position = UDim2.new(1, 0, 0.5, 0)
    Knob.Size = UDim2.new(0, 12, 0, 12)
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)
    
    local dragging = false
    local function updateSlider(input)
        local relative = math.clamp((input.Position.X - SliderBg.AbsolutePosition.X) / SliderBg.AbsoluteSize.X, 0, 1)
        local result = math.floor(min + ((max - min) * relative))
        
        TweenService:Create(SliderFill, TweenInfo.new(0.1), {Size = UDim2.new(relative, 0, 1, 0)}):Play()
        ValueLbl.Text = tostring(result)
        callback(result)
    end
    
    SliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateSlider(input)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ==========================================
-- ESTRUTURANDO A ABA DE AIMBOT (DUAL-PANEL)
-- ==========================================

local function createCyclerFeature(parent, title, options, defaultIdx, callback)
    local Wrapper = Instance.new("Frame", parent)
    Wrapper.BackgroundTransparency = 1
    Wrapper.Size = UDim2.new(1, 0, 0, 40)
    
    local TitleLbl = Instance.new("TextLabel", Wrapper)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.new(0, 15, 0, 0)
    TitleLbl.Size = UDim2.new(0, 100, 1, 0)
    TitleLbl.Font = Enum.Font.GothamMedium
    TitleLbl.Text = title
    TitleLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    TitleLbl.TextSize = 13
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local ValueBtn = Instance.new("TextButton", Wrapper)
    ValueBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ValueBtn.AnchorPoint = Vector2.new(1, 0.5)
    ValueBtn.Position = UDim2.new(1, -15, 0.5, 0)
    ValueBtn.Size = UDim2.new(0, 80, 0, 24)
    ValueBtn.Text = options[defaultIdx] or options[1]
    ValueBtn.Font = Enum.Font.GothamBold
    ValueBtn.TextColor3 = ThemeColor
    ValueBtn.TextSize = 12
    Instance.new("UICorner", ValueBtn).CornerRadius = UDim.new(0, 4)
    local Stroke = Instance.new("UIStroke", ValueBtn)
    Stroke.Color = Color3.fromRGB(60, 60, 60)
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    local idx = defaultIdx
    ValueBtn.MouseButton1Click:Connect(function()
        idx = idx + 1
        if idx > #options then idx = 1 end
        ValueBtn.Text = options[idx]
        callback(options[idx])
    end)
end

local function createKeybindFeature(parent, title, defaultKey, callback)
    local Wrapper = Instance.new("Frame", parent)
    Wrapper.BackgroundTransparency = 1
    Wrapper.Size = UDim2.new(1, 0, 0, 40)
    
    local TitleLbl = Instance.new("TextLabel", Wrapper)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.new(0, 15, 0, 0)
    TitleLbl.Size = UDim2.new(0, 100, 1, 0)
    TitleLbl.Font = Enum.Font.GothamMedium
    TitleLbl.Text = title
    TitleLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    TitleLbl.TextSize = 13
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local BindBtn = Instance.new("TextButton", Wrapper)
    BindBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    BindBtn.AnchorPoint = Vector2.new(1, 0.5)
    BindBtn.Position = UDim2.new(1, -15, 0.5, 0)
    BindBtn.Size = UDim2.new(0, 60, 0, 24)
    BindBtn.Text = defaultKey.Name
    BindBtn.Font = Enum.Font.GothamBold
    BindBtn.TextColor3 = ThemeColor
    BindBtn.TextSize = 12
    Instance.new("UICorner", BindBtn).CornerRadius = UDim.new(0, 4)
    local Stroke = Instance.new("UIStroke", BindBtn)
    Stroke.Color = Color3.fromRGB(60, 60, 60)
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    local isBinding = false
    BindBtn.MouseButton1Click:Connect(function()
        isBinding = true
        BindBtn.Text = "..."
        Stroke.Color = ThemeColor
    end)
    
    game:GetService("UserInputService").InputBegan:Connect(function(input)
        if isBinding and input.UserInputType == Enum.UserInputType.Keyboard then
            isBinding = false
            BindBtn.Text = input.KeyCode.Name
            Stroke.Color = Color3.fromRGB(60, 60, 60)
            callback(input.KeyCode)
        end
    end)
end

local AimConfig = {
    Enabled = false,
    Crosshair = "Default",
    ShowFov = false,
    VisibleCheck = false,
    TargetDeads = false,
    TargetNPC = false,
    TargetBone = "Head",
    FovRadius = 80,
    FovThickness = 2,
    FovOpacity = 3,
    FovColor = ThemeColor,
    Smoothness = 3,
    MaxDistance = 150,
    Bypass = true
}

-- ==========================================
-- ESTRUTURANDO A ABA DE AIMBOT (ESTILO ESP)
-- ==========================================

createHeaderTag(PageAim, "Aimbot General", "rbxassetid://74769418361915")
local BoxAim = createContentBox(PageAim)

createToggleFeature(BoxAim, "Enable Aimbot", false, nil, function(state) AimConfig.Enabled = state end)
createToggleFeature(BoxAim, "Show Aimbot Fov", false, nil, function(state) AimConfig.ShowFov = state end)
createToggleFeature(BoxAim, "Visible Check", false, nil, function(state) AimConfig.VisibleCheck = state end)
createToggleFeature(BoxAim, "Aimbot Target Deads", false, nil, function(state) AimConfig.TargetDeads = state end)
createToggleFeature(BoxAim, "Aimbot Target NPC", false, nil, function(state) AimConfig.TargetNPC = state end)

createHeaderTag(PageAim, "Configurações", "rbxassetid://129275667736003")
local BoxAimConfig = createContentBox(PageAim)

createSliderFeature(BoxAimConfig, "Aimbot Fov Size", 10, 500, AimConfig.FovRadius, function(val) AimConfig.FovRadius = val end)
createSliderFeature(BoxAimConfig, "Aimbot Smoothness", 1, 10, AimConfig.Smoothness, function(val) AimConfig.Smoothness = val end)
createSliderFeature(BoxAimConfig, "Max Distance", 50, 1000, AimConfig.MaxDistance, function(val) AimConfig.MaxDistance = val end)
createToggleFeature(BoxAimConfig, "Aimbot Bypass", true, nil, function(state) AimConfig.Bypass = state end)
createCyclerFeature(BoxAimConfig, "Target Part", {"Head", "UpperTorso", "LowerTorso"}, 1, function(val) AimConfig.TargetBone = val end)
createCyclerFeature(BoxAimConfig, "Crosshair Style", {"Default", "GTA", "Dot"}, 1, function(val) AimConfig.Crosshair = val end)

createHeaderTag(PageAim, "Customizações Visuais", "rbxassetid://129275667736003")
local BoxAimVis = createContentBox(PageAim)
createSliderFeature(BoxAimVis, "Fov Thickness", 1, 10, AimConfig.FovThickness, function(val) AimConfig.FovThickness = val end)
createSliderFeature(BoxAimVis, "Fov Opacity", 1, 10, AimConfig.FovOpacity, function(val) AimConfig.FovOpacity = val end)
createCyclerFeature(BoxAimVis, "Fov Color", {"Blue", "Red", "Green", "White", "Purple"}, 1, function(val)
    if val == "Blue" then AimConfig.FovColor = ThemeColor
    elseif val == "Red" then AimConfig.FovColor = Color3.fromRGB(255, 50, 50)
    elseif val == "Green" then AimConfig.FovColor = Color3.fromRGB(50, 255, 50)
    elseif val == "White" then AimConfig.FovColor = Color3.fromRGB(255, 255, 255)
    elseif val == "Purple" then AimConfig.FovColor = Color3.fromRGB(150, 50, 255)
    end
end)

-- Imagem/Customização de Mira Pedida (ID 139554861833127) implementada via Desenho no RenderStepped

-- ==========================================
-- MODAL DE CONFIGURAÇÃO DO ESP
-- ==========================================

local ESPConfigModal = Instance.new("Frame")
ESPConfigModal.Name = "ESPConfigModal"
ESPConfigModal.Parent = ScreenGui -- Anexado diretamente à tela pro modal flutuar acima de tudo
ESPConfigModal.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ESPConfigModal.BackgroundTransparency = 0 -- Sólido
ESPConfigModal.BorderSizePixel = 0
ESPConfigModal.AnchorPoint = Vector2.new(0.5, 0.5)
ESPConfigModal.Position = UDim2.new(0.5, 0, 0.5, 0)
ESPConfigModal.Size = UDim2.new(0, 300, 0, 320)
ESPConfigModal.ZIndex = 50
ESPConfigModal.Visible = false -- Fica escondido até clicar na engrenagem

local MCorner = Instance.new("UICorner")
MCorner.CornerRadius = UDim.new(0, 12)
MCorner.Parent = ESPConfigModal

local MStroke = Instance.new("UIStroke")
MStroke.Parent = ESPConfigModal
MStroke.Color = ThemeColor
MStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MStroke.Thickness = 1
MStroke.Transparency = 0.5

-- Botão de fechar o modal
local MCloseBtn = Instance.new("TextButton")
MCloseBtn.Parent = ESPConfigModal
MCloseBtn.BackgroundTransparency = 1
MCloseBtn.Position = UDim2.new(1, -30, 0, 10)
MCloseBtn.Size = UDim2.new(0, 20, 0, 20)
MCloseBtn.Text = "X"
MCloseBtn.Font = Enum.Font.GothamBold
MCloseBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
MCloseBtn.TextSize = 16

MCloseBtn.MouseButton1Click:Connect(function()
    TweenService:Create(ESPConfigModal, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 300, 0, 0), BackgroundTransparency = 1}):Play()
    task.wait(0.2)
    ESPConfigModal.Visible = false
end)

local MTitle = Instance.new("TextLabel")
MTitle.Parent = ESPConfigModal
MTitle.BackgroundTransparency = 1
MTitle.Position = UDim2.new(0, 15, 0, 10)
MTitle.Size = UDim2.new(0, 200, 0, 20)
MTitle.Font = Enum.Font.GothamBold
MTitle.Text = "Configurações de ESP"
MTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
MTitle.TextSize = 14
MTitle.TextXAlignment = Enum.TextXAlignment.Left

local MLine = Instance.new("Frame")
MLine.Parent = ESPConfigModal
MLine.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
MLine.BorderSizePixel = 0
MLine.Position = UDim2.new(0, 15, 0, 35)
MLine.Size = UDim2.new(1, -30, 0, 1)

local MContent = Instance.new("Frame")
MContent.Parent = ESPConfigModal
MContent.BackgroundTransparency = 1
MContent.Position = UDim2.new(0, 0, 0, 40)
MContent.Size = UDim2.new(1, 0, 1, -40)
MContent.ClipsDescendants = true

local MLayout = Instance.new("UIListLayout")
MLayout.Parent = MContent
MLayout.SortOrder = Enum.SortOrder.LayoutOrder

local ESPConfig = {
    Master = false,
    Box = false,
    NickName = false,
    Distance = false,
    Color = ThemeColor -- Custom Color property
}

createToggleFeature(MContent, "Exibir Box 2D", false, nil, function(state) ESPConfig.Box = state end)
createToggleFeature(MContent, "Exibir Nickname", false, nil, function(state) ESPConfig.NickName = state end)
createToggleFeature(MContent, "Exibir Distância", false, nil, function(state) ESPConfig.Distance = state end)

-- Color Picker Block
local function createColorPicker(parent, name, defaultColor, callback)
    local Wrapper = Instance.new("Frame", parent)
    Wrapper.BackgroundTransparency = 1
    Wrapper.Size = UDim2.new(1, 0, 0, 35)

    local Title = Instance.new("TextLabel", Wrapper)
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 15, 0, 0)
    Title.Size = UDim2.new(0, 150, 1, 0)
    Title.Font = Enum.Font.Gotham
    Title.Text = name
    Title.TextColor3 = Color3.fromRGB(200, 200, 200)
    Title.TextSize = 13
    Title.TextXAlignment = Enum.TextXAlignment.Left
    
    local ColorBtn = Instance.new("TextButton", Wrapper)
    ColorBtn.AnchorPoint = Vector2.new(1, 0.5)
    ColorBtn.Position = UDim2.new(1, -20, 0.5, 0)
    ColorBtn.Size = UDim2.new(0, 40, 0, 20)
    ColorBtn.BackgroundColor3 = defaultColor
    ColorBtn.Text = ""
    Instance.new("UICorner", ColorBtn).CornerRadius = UDim.new(0, 4)
    local Stroke = Instance.new("UIStroke", ColorBtn)
    Stroke.Color = Color3.fromRGB(60, 60, 60)
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    -- Very basic cyclic color change on click (Blue -> White -> Red -> Green)
    local colors = {ThemeColor, Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 60, 60), Color3.fromRGB(60, 255, 60), Color3.fromRGB(255, 255, 60), Color3.fromRGB(255, 60, 255)}
    local idx = 1
    ColorBtn.MouseButton1Click:Connect(function()
        idx = idx + 1
        if idx > #colors then idx = 1 end
        local newC = colors[idx]
        TweenService:Create(ColorBtn, TweenInfo.new(0.3), {BackgroundColor3 = newC}):Play()
        callback(newC)
    end)
end

createColorPicker(MContent, "Cor Principal ESP", ThemeColor, function(c)
    ESPConfig.Color = c
end)

-- ==========================================
-- ESTRUTURANDO A ABA ESP DENTRO DE JOGADORES
-- ==========================================

createHeaderTag(PageUsers, "ESP", "rbxthumb://type=Asset&id=102787053049011&w=150&h=150") -- Icone pedido
local BoxESP = createContentBox(PageUsers)
createToggleFeature(BoxESP, "ESP Master", true, function()
    -- Callback do Config Icon
    ESPConfigModal.Visible = true
    ESPConfigModal.Size = UDim2.new(0, 300, 0, 0)
    ESPConfigModal.BackgroundTransparency = 1
    TweenService:Create(ESPConfigModal, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 300, 0, 395), BackgroundTransparency = 0}):Play()
end, function(state)
    ESPConfig.Master = state
    -- Sistema global de ESP é ativado/desativado por aqui
end)

-- ==========================================
-- ESTRUTURANDO A ABA PLAYERS (SIDE-BY-SIDE)
-- ==========================================
createHeaderTag(PageUsers, "Players", "rbxthumb://type=Asset&id=105285954402969&w=150&h=150")

local DualContainer = Instance.new("Frame")
DualContainer.Parent = PageUsers
DualContainer.BackgroundTransparency = 1
DualContainer.Size = UDim2.new(1, -20, 0, 360)
DualContainer.Position = UDim2.new(0, 10, 0, 0)

local DualLayout = Instance.new("UIListLayout")
DualLayout.Parent = DualContainer
DualLayout.FillDirection = Enum.FillDirection.Horizontal
DualLayout.SortOrder = Enum.SortOrder.LayoutOrder
DualLayout.Padding = UDim.new(0, 10)

-- Left Box: Player List
local PlayerListBox = Instance.new("Frame")
PlayerListBox.Parent = DualContainer
PlayerListBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
PlayerListBox.BackgroundTransparency = 0.5
PlayerListBox.Size = UDim2.new(0.5, -5, 1, 0)
local pbCorner = Instance.new("UICorner")
pbCorner.CornerRadius = UDim.new(0, 6)
pbCorner.Parent = PlayerListBox
local pStroke = Instance.new("UIStroke", PlayerListBox)
pStroke.Color = Color3.fromRGB(40, 40, 40)
pStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Player List Scroller
local PlayerScroll = Instance.new("ScrollingFrame")
PlayerScroll.Parent = PlayerListBox
PlayerScroll.BackgroundTransparency = 1
PlayerScroll.Size = UDim2.new(1, 0, 1, 0)
PlayerScroll.ScrollBarThickness = 2
local psLayout = Instance.new("UIListLayout", PlayerScroll)
psLayout.Padding = UDim.new(0, 5)
psLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local psPad = Instance.new("UIPadding", PlayerScroll)
psPad.PaddingTop = UDim.new(0, 10)
psPad.PaddingBottom = UDim.new(0, 10)
psLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    PlayerScroll.CanvasSize = UDim2.new(0, 0, 0, psLayout.AbsoluteContentSize.Y + 20)
end)

-- Right Box: Functions
local FuncBox = Instance.new("Frame")
FuncBox.Parent = DualContainer
FuncBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
FuncBox.BackgroundTransparency = 0.5
FuncBox.Size = UDim2.new(0.5, -5, 1, 0)
local fbCorner = Instance.new("UICorner")
fbCorner.CornerRadius = UDim.new(0, 6)
fbCorner.Parent = FuncBox
local fStroke = Instance.new("UIStroke", FuncBox)
fStroke.Color = Color3.fromRGB(40, 40, 40)
fStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Player Selected Title
local SelectedLabel = Instance.new("TextLabel")
SelectedLabel.Parent = FuncBox
SelectedLabel.BackgroundTransparency = 1
SelectedLabel.Position = UDim2.new(0, 0, 0, 15)
SelectedLabel.Size = UDim2.new(1, 0, 0, 20)
SelectedLabel.Font = Enum.Font.GothamBold
SelectedLabel.Text = "Nenhum Selecionado"
SelectedLabel.TextColor3 = ThemeColor
SelectedLabel.TextSize = 14
SelectedLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Info Labels Container
local InfoList = Instance.new("Frame")
InfoList.Parent = FuncBox
InfoList.BackgroundTransparency = 1
InfoList.Position = UDim2.new(0, 15, 0, 50)
InfoList.Size = UDim2.new(1, -30, 0, 80)
local InfoLayout = Instance.new("UIListLayout", InfoList)
InfoLayout.Padding = UDim.new(0, 8)

local pNameLbl = Instance.new("TextLabel", InfoList)
pNameLbl.BackgroundTransparency = 1
pNameLbl.Size = UDim2.new(1, 0, 0, 14)
pNameLbl.Font = Enum.Font.GothamMedium
pNameLbl.Text = "Nick: -"
pNameLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
pNameLbl.TextSize = 13
pNameLbl.TextXAlignment = Enum.TextXAlignment.Left

local pDistLbl = Instance.new("TextLabel", InfoList)
pDistLbl.BackgroundTransparency = 1
pDistLbl.Size = UDim2.new(1, 0, 0, 14)
pDistLbl.Font = Enum.Font.GothamMedium
pDistLbl.Text = "Distância: -"
pDistLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
pDistLbl.TextSize = 13
pDistLbl.TextXAlignment = Enum.TextXAlignment.Left

local pHpLbl = Instance.new("TextLabel", InfoList)
pHpLbl.BackgroundTransparency = 1
pHpLbl.Size = UDim2.new(1, 0, 0, 14)
pHpLbl.Font = Enum.Font.GothamMedium
pHpLbl.Text = "Health: -"
pHpLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
pHpLbl.TextSize = 13
pHpLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Action Buttons
local function createActionButton(parent, text, posY)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    btn.Position = UDim2.new(0.5, -60, 0, posY)
    btn.Size = UDim2.new(0, 120, 0, 30)
    btn.Text = text
    btn.Font = Enum.Font.Gotham
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.TextSize = 13
    local cr = Instance.new("UICorner", btn)
    cr.CornerRadius = UDim.new(0, 4)
    local st = Instance.new("UIStroke", btn)
    st.Color = Color3.fromRGB(50, 50, 50)
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    btn.MouseEnter:Connect(function() TweenService:Create(st, TweenInfo.new(0.2), {Color = ThemeColor}):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(st, TweenInfo.new(0.2), {Color = Color3.fromRGB(50, 50, 50)}):Play() end)
    
    return btn
end

local BtnSpectate = createActionButton(FuncBox, "Spectate Player", 180)
local BtnTP = createActionButton(FuncBox, "Tp Player", 220)

-- Logic Variables for Users Tab
local CurrentSelectedPlayer = nil
local playerButtons = {}

local function SelectTargetPlayer(plr, btn, dot, textLbl)
    CurrentSelectedPlayer = plr
    SelectedLabel.Text = plr.Name
    pNameLbl.Text = "Nick: " .. plr.Name
    
    -- Reset others
    for _, pb in ipairs(playerButtons) do
        TweenService:Create(pb.Dot, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
        TweenService:Create(pb.Text, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(180, 180, 180)}):Play()
    end
    
    -- Highlight this one
    TweenService:Create(dot, TweenInfo.new(0.2), {BackgroundTransparency = 0}):Play()
    TweenService:Create(textLbl, TweenInfo.new(0.2), {TextColor3 = ThemeColor}):Play()
end

local function CreatePlayerButton(plr)
    local PlayerBtn = Instance.new("TextButton")
    PlayerBtn.Parent = PlayerScroll
    PlayerBtn.BackgroundTransparency = 1 -- Sem fundo para não ficar barra preta
    PlayerBtn.Size = UDim2.new(1, -20, 0, 30)
    PlayerBtn.Text = ""
    Instance.new("UICorner", PlayerBtn).CornerRadius = UDim.new(0, 4)
    
    local SelectDot = Instance.new("Frame", PlayerBtn)
    SelectDot.AnchorPoint = Vector2.new(0, 0.5)
    SelectDot.BackgroundColor3 = ThemeColor
    SelectDot.Position = UDim2.new(0, 8, 0.5, 0)
    SelectDot.Size = UDim2.new(0, 8, 0, 8)
    SelectDot.BackgroundTransparency = 1
    Instance.new("UICorner", SelectDot).CornerRadius = UDim.new(1, 0)
    
    local NameLbl = Instance.new("TextLabel", PlayerBtn)
    NameLbl.BackgroundTransparency = 1
    NameLbl.Position = UDim2.new(0, 24, 0, 0)
    NameLbl.Size = UDim2.new(1, -30, 1, 0)
    NameLbl.Font = Enum.Font.Gotham
    NameLbl.Text = plr.Name
    NameLbl.TextColor3 = Color3.fromRGB(180, 180, 180)
    NameLbl.TextSize = 13
    NameLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Efeito de Zoom no Hover focado apenas no Nome
    local TextScale = Instance.new("UIScale", NameLbl)
    PlayerBtn.MouseEnter:Connect(function()
        TweenService:Create(TextScale, TweenInfo.new(0.2), {Scale = 1.05}):Play()
        if CurrentSelectedPlayer ~= plr then
            TweenService:Create(NameLbl, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end
    end)
    PlayerBtn.MouseLeave:Connect(function()
        TweenService:Create(TextScale, TweenInfo.new(0.2), {Scale = 1}):Play()
        if CurrentSelectedPlayer ~= plr then
            TweenService:Create(NameLbl, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(180, 180, 180)}):Play()
        end
    end)
    
    PlayerBtn.MouseButton1Click:Connect(function()
        SelectTargetPlayer(plr, PlayerBtn, SelectDot, NameLbl)
    end)
    
    table.insert(playerButtons, {Btn = PlayerBtn, Dot = SelectDot, Text = NameLbl, Player = plr})
end

local function RefreshPlayerList()
    for _, v in pairs(PlayerScroll:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end
    playerButtons = {}
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            CreatePlayerButton(plr)
        end
    end
end
RefreshPlayerList()
Players.PlayerAdded:Connect(function(plr) RefreshPlayerList() end)
Players.PlayerRemoving:Connect(function(plr) 
    if CurrentSelectedPlayer == plr then
        CurrentSelectedPlayer = nil
        SelectedLabel.Text = "Nenhum Selecionado"
        pNameLbl.Text = "Nick: -"
        pDistLbl.Text = "Distância: -"
        pHpLbl.Text = "Health: -"
    end
    RefreshPlayerList() 
end)

-- Ações Especiais do Player Func
local isSpectating = false
BtnSpectate.MouseButton1Click:Connect(function()
    if not CurrentSelectedPlayer then return end
    isSpectating = not isSpectating
    local TargetChar = CurrentSelectedPlayer.Character
    if isSpectating and TargetChar and TargetChar:FindFirstChild("Humanoid") then
        workspace.CurrentCamera.CameraSubject = TargetChar.Humanoid
        BtnSpectate.Text = "Stop Spectate"
        TweenService:Create(BtnSpectate, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40, 40, 40)}):Play()
    else
        isSpectating = false
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            workspace.CurrentCamera.CameraSubject = LocalPlayer.Character.Humanoid
        end
        BtnSpectate.Text = "Spectate Player"
        TweenService:Create(BtnSpectate, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(25, 25, 25)}):Play()
    end
end)

BtnTP.MouseButton1Click:Connect(function()
    if not CurrentSelectedPlayer then return end
    local tpChar = LocalPlayer.Character
    local targetChar = CurrentSelectedPlayer.Character
    if tpChar and tpChar:FindFirstChild("HumanoidRootPart") and targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
        tpChar.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3) -- Tp pra trás do cara
        getgenv().BielMenu_Notify("TP", "Teleportado para " .. CurrentSelectedPlayer.Name, 3)
    end
end)

-- Loop de Atualização em Tempo Real (Infos do Player Selecionado)
game:GetService("RunService").RenderStepped:Connect(function()
    if CurrentSelectedPlayer and CurrentSelectedPlayer.Parent then
        local targetChar = CurrentSelectedPlayer.Character
        local tpChar = LocalPlayer.Character
        if targetChar and tpChar then
            local tRoot = targetChar:FindFirstChild("HumanoidRootPart")
            local mRoot = tpChar:FindFirstChild("HumanoidRootPart")
            local hum = targetChar:FindFirstChild("Humanoid")
            
            if tRoot and mRoot then
                local dist = (mRoot.Position - tRoot.Position).Magnitude
                pDistLbl.Text = "Distância: " .. math.floor(dist) .. "m"
            else
                pDistLbl.Text = "Distância: -"
            end
            
            if hum then
                pHpLbl.Text = "Health: " .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
            else
                pHpLbl.Text = "Health: -"
            end
        else
            pDistLbl.Text = "Distância: -"
            pHpLbl.Text = "Health: -"
        end
    end
end)

-- ==========================================
-- ESTRUTURANDO A ABA DE EXPLOITS
-- ==========================================
local ExploitConfig = {
    JumpInf = false,
    JumpPower = 50,
    Speed = false,
    SpeedValue = 100,
    TPTool = false,
    Spin = false,
    SpinSpeed = 50,
    GodMode = false,
    Fly = false,
    FlySpeed = 50
}

local function createMiniModal(title, sliderName, min, max, default, callback)
    local Modal = Instance.new("Frame")
    Modal.Parent = ScreenGui
    Modal.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    Modal.AnchorPoint = Vector2.new(0.5, 0.5)
    Modal.Position = UDim2.new(0.5, 0, 0.5, 0)
    Modal.Size = UDim2.new(0, 300, 0, 150)
    Modal.ZIndex = 50
    Modal.Visible = false
    Instance.new("UICorner", Modal).CornerRadius = UDim.new(0, 12)
    local ms = Instance.new("UIStroke", Modal)
    ms.Color = ThemeColor
    ms.Thickness = 1
    ms.Transparency = 0.5

    local CloseBtn = Instance.new("TextButton", Modal)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Position = UDim2.new(1, -30, 0, 10)
    CloseBtn.Size = UDim2.new(0, 20, 0, 20)
    CloseBtn.Text = "X"
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    CloseBtn.TextSize = 16
    CloseBtn.ZIndex = 51

    CloseBtn.MouseButton1Click:Connect(function()
        TweenService:Create(Modal, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 300, 0, 0)}):Play()
        task.wait(0.2)
        Modal.Visible = false
    end)

    local MTitle = Instance.new("TextLabel", Modal)
    MTitle.BackgroundTransparency = 1
    MTitle.Position = UDim2.new(0, 15, 0, 10)
    MTitle.Size = UDim2.new(0, 200, 0, 20)
    MTitle.Font = Enum.Font.GothamBold
    MTitle.Text = title
    MTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    MTitle.TextSize = 14
    MTitle.TextXAlignment = Enum.TextXAlignment.Left

    local MLine = Instance.new("Frame", Modal)
    MLine.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    MLine.BorderSizePixel = 0
    MLine.Position = UDim2.new(0, 15, 0, 35)
    MLine.Size = UDim2.new(1, -30, 0, 1)

    local Content = Instance.new("Frame", Modal)
    Content.BackgroundTransparency = 1
    Content.Position = UDim2.new(0, 0, 0, 40)
    Content.Size = UDim2.new(1, 0, 1, -40)
    Instance.new("UIListLayout", Content)

    createSliderFeature(Content, sliderName, min, max, default, callback)

    return Modal
end

local JumpModal = createMiniModal("Config Jump", "Jump Power", 10, 500, ExploitConfig.JumpPower, function(v) ExploitConfig.JumpPower = v end)
local SpeedModal = createMiniModal("Config Speed", "Velocidade", 16, 1500, ExploitConfig.SpeedValue, function(v) ExploitConfig.SpeedValue = v end)
local SpinModal = createMiniModal("Config Spin", "Velocidade Spin", 10, 500, ExploitConfig.SpinSpeed, function(v) ExploitConfig.SpinSpeed = v end)
local FlyModal = createMiniModal("Config Fly", "Velocidade Fly", 10, 500, ExploitConfig.FlySpeed, function(v) ExploitConfig.FlySpeed = v end)

local function openExploitModal(modal)
    modal.Visible = true
    modal.Size = UDim2.new(0, 300, 0, 0)
    TweenService:Create(modal, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 300, 0, 150)}):Play()
end

createHeaderTag(PageExploits, "Movimentação", "rbxthumb://type=Asset&id=139206007686767&w=150&h=150")
local BoxMove = createContentBox(PageExploits)

createToggleFeature(BoxMove, "Inf Jump / Força", true, function() openExploitModal(JumpModal) end, function(state) ExploitConfig.JumpInf = state end, "139206007686767")
createToggleFeature(BoxMove, "Speed Hack", true, function() openExploitModal(SpeedModal) end, function(state) ExploitConfig.Speed = state end, "75034848428281")
createToggleFeature(BoxMove, "Fly", true, function() openExploitModal(FlyModal) end, function(state) ExploitConfig.Fly = state end, "102516695605813")

createHeaderTag(PageExploits, "Combat & Misc", "rbxthumb://type=Asset&id=130813180717852&w=150&h=150")
local BoxCombat = createContentBox(PageExploits)

createToggleFeature(BoxCombat, "TP Tool", false, nil, function(state)
    ExploitConfig.TPTool = state
    if state then
        getgenv().BielMenu_Notify("TP Tool", "Ferramenta recebida no inventário!", 3)
        local tool = Instance.new("Tool")
        tool.Name = "TP Tool"
        tool.RequiresHandle = false
        tool.Parent = LocalPlayer:WaitForChild("Backpack")
        tool.Activated:Connect(function()
            if not ExploitConfig.TPTool then return end
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and Mouse.Hit then
                LocalPlayer.Character.HumanoidRootPart.CFrame = Mouse.Hit + Vector3.new(0, 3, 0)
            end
        end)
    else
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if bp then
            for _, t in pairs(bp:GetChildren()) do
                if t.Name == "TP Tool" then t:Destroy() end
            end
        end
        if LocalPlayer.Character then
            for _, t in pairs(LocalPlayer.Character:GetChildren()) do
                if t.Name == "TP Tool" then t:Destroy() end
            end
        end
    end
end, "130813180717852")

createToggleFeature(BoxCombat, "Spin Bot", true, function() openExploitModal(SpinModal) end, function(state) 
    ExploitConfig.Spin = state 
    if not state and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local bp = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("SpinBotBody")
        if bp then bp:Destroy() end
    end
end, "98930247792933")

createToggleFeature(BoxCombat, "Invisível", false, nil, function(state) 
    if state then 
        getgenv().BielMenu_Notify("Exploit", "Script 'Invisível' ativado!", 3)
        pcall(function()
            loadstring(game:HttpGet('https://pastebin.com/raw/3Rnd9rHf'))()
        end)
    end
end, "85731388371360") -- Reutilizando icone do FreeCam ou semelhante

createToggleFeature(BoxCombat, "God Mode (ACS)", false, nil, function(state) 
    ExploitConfig.GodMode = state 
    if state then getgenv().BielMenu_Notify("God Mode", "God Mode em andamento! (Depende do Game)", 3) end
end, "92052542665513")

-- ==========================================
-- ESTRUTURANDO A ABA DE TROLL
-- ==========================================
createHeaderTag(PageTroll, "Diversos", "rbxthumb://type=Asset&id=133396648927872&w=150&h=150")
local BoxTroll = createContentBox(PageTroll)

createToggleFeature(BoxTroll, "Comer Jogador (Bang)", false, nil, function(state) 
    if state then 
        getgenv().BielMenu_Notify("Troll", "Script 'Comer Jogador' ativado!", 3)
        pcall(function()
            loadstring(game:HttpGetAsync("https://mark-scripts.onrender.com/raw/Fe-Bang-Script-2b03a364"))()
        end)
    end
end, "133396648927872")

createToggleFeature(BoxTroll, "Emotes UGC", false, nil, function(state) 
    if state then 
        getgenv().BielMenu_Notify("Troll", "Script 'Emotes UGC' ativado!", 3)
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/Rootleak/roblox/refs/heads/main/main.lua"))()
        end)
    end
end, "105652936746979")

createToggleFeature(BoxTroll, "Dex", false, nil, function(state) 
    if state then 
        getgenv().BielMenu_Notify("Troll", "Script 'Dex Explorer' ativado!", 3)
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))()
        end)
    end
end, "83284705030283")

createToggleFeature(BoxTroll, "FreeCam", false, nil, function(state) 
    if state then 
        getgenv().BielMenu_Notify("Troll", "Script 'FreeCam' ativado!", 3)
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/GX6MytJm"))()
        end)
    end
end, "85731388371360")

-- 5. Botões Superiores Direitos (Fechar e Configurações)
local ButtonsContainer = Instance.new("Frame")

ButtonsContainer.Name = "TopButtons"
ButtonsContainer.Parent = MainWindow
ButtonsContainer.BackgroundTransparency = 1
ButtonsContainer.AnchorPoint = Vector2.new(1, 0)
ButtonsContainer.Position = UDim2.new(1, -15, 0, 15) -- Canto superior direito
ButtonsContainer.Size = UDim2.new(0, 90, 0, 35)

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = ButtonsContainer
UIListLayout.FillDirection = Enum.FillDirection.Horizontal
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
UIListLayout.Padding = UDim.new(0, 10)

-- Botão Configuração (Ícone)
local ConfigBtn = Instance.new("ImageButton")
ConfigBtn.Name = "ConfigBtn"
ConfigBtn.Parent = ButtonsContainer
ConfigBtn.BackgroundTransparency = 1
ConfigBtn.Size = UDim2.new(0, 28, 0, 28)
ConfigBtn.Image = "rbxassetid://3926307971" -- Ícone de engrenagem do Material Design (Roblox)
ConfigBtn.ImageRectOffset = Vector2.new(324, 124)
ConfigBtn.ImageRectSize = Vector2.new(36, 36)
ConfigBtn.ImageColor3 = Color3.fromRGB(180, 180, 180)

-- Botão Minimizar (Ícone de subtrair)
local MinimizeBtn = Instance.new("ImageButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Parent = ButtonsContainer
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Image = "rbxassetid://3926305904" -- Ícone generico, ajustado com RectOffset
MinimizeBtn.ImageRectOffset = Vector2.new(884, 284) -- Offset para icone "-"
MinimizeBtn.ImageRectSize = Vector2.new(36, 36)
MinimizeBtn.ImageColor3 = Color3.fromRGB(180, 180, 180)

-- Botão Fechar (Ícone)
local CloseBtn = Instance.new("ImageButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Parent = ButtonsContainer
CloseBtn.BackgroundTransparency = 1
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Image = "rbxassetid://3926305904" -- Ícone de X do Material Design (Roblox)
CloseBtn.ImageRectOffset = Vector2.new(924, 724)
CloseBtn.ImageRectSize = Vector2.new(36, 36)
CloseBtn.ImageColor3 = Color3.fromRGB(180, 180, 180)

-- Efeitos Hover e Clique Suave
local function applyHoverEffect(button, hoverColor, defaultColor)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {ImageColor3 = hoverColor}):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {ImageColor3 = defaultColor}):Play()
    end)
end

applyHoverEffect(ConfigBtn, Color3.fromRGB(255, 255, 255), Color3.fromRGB(180, 180, 180))
applyHoverEffect(MinimizeBtn, Color3.fromRGB(255, 255, 255), Color3.fromRGB(180, 180, 180))
applyHoverEffect(CloseBtn, Color3.fromRGB(255, 60, 60), Color3.fromRGB(180, 180, 180))

-- Lógica de minimizar/abrir o menu
local menuOpen = true

local function toggleMenu()
    menuOpen = not menuOpen
    if menuOpen then
        -- Abre o menu
        FloatingToggle.Visible = false
        MainWindow.Visible = true
        TweenService:Create(MainWindow, tweenInfo, {Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    else
        -- Minimiza o menu
        TweenService:Create(MainWindow, tweenInfo, {Position = UDim2.new(0.5, 0, 1.5, 0)}):Play()
        task.wait(0.5) -- Espera a animação um pouco antes de sumir
        MainWindow.Visible = false
        FloatingToggle.Visible = true
    end
end

MinimizeBtn.MouseButton1Click:Connect(toggleMenu)
FloatingToggle.MouseButton1Click:Connect(toggleMenu)


-- 5. Painel de Configurações (Anexado diretamente ao lado do menu, SEM BORDAS EXTRAS)
local ConfigPanel = Instance.new("Frame")
ConfigPanel.Name = "ConfigPanel"
ConfigPanel.Parent = MainWindow -- Anexado ao MainWindow para se fundirem no movimento!
ConfigPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ConfigPanel.BackgroundTransparency = 0.05
ConfigPanel.BorderSizePixel = 0

-- Inicialmente fechada (Tamanho X = 0)
ConfigPanel.Size = UDim2.new(0, 0, 1, 0) 
-- Fica presa a 15 pixels de distância para a direita do menu principal
ConfigPanel.Position = UDim2.new(1, 15, 0, 0) 
ConfigPanel.ClipsDescendants = true -- Isso faz com que os itens dentro dela sumam ao fechar!

local ConfigCorner = Instance.new("UICorner")
ConfigCorner.CornerRadius = UDim.new(0, 16)
ConfigCorner.Parent = ConfigPanel

-- Título dentro da Configuração
local ConfigTitle = Instance.new("TextLabel")
ConfigTitle.Parent = ConfigPanel
ConfigTitle.BackgroundTransparency = 1
ConfigTitle.Size = UDim2.new(0, 250, 0, 40) -- Fica fixo com 250 de largura pra não encolher o texto feio
ConfigTitle.Position = UDim2.new(0, 0, 0, 10)
ConfigTitle.Font = Enum.Font.GothamBold
ConfigTitle.Text = "CONFIG"
ConfigTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
ConfigTitle.TextSize = 20
ConfigTitle.TextXAlignment = Enum.TextXAlignment.Center

-- Linha separadora
local ConfigSeparator = Instance.new("Frame")
ConfigSeparator.Parent = ConfigPanel
ConfigSeparator.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ConfigSeparator.BorderSizePixel = 0
ConfigSeparator.Size = UDim2.new(0, 210, 0, 2)
ConfigSeparator.Position = UDim2.new(0, 20, 0, 50)

-- Botão/Atalho para Minimizar o Menu
local KeybindTitle = Instance.new("TextLabel")
KeybindTitle.Parent = ConfigPanel
KeybindTitle.BackgroundTransparency = 1
KeybindTitle.Position = UDim2.new(0, 20, 0, 70)
KeybindTitle.Size = UDim2.new(0, 200, 0, 20)
KeybindTitle.Font = Enum.Font.Gotham
KeybindTitle.Text = "Tecla Min/Max"
KeybindTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
KeybindTitle.TextSize = 14
KeybindTitle.TextXAlignment = Enum.TextXAlignment.Left

local KeybindBtn = Instance.new("TextButton")
KeybindBtn.Parent = ConfigPanel
KeybindBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
KeybindBtn.Position = UDim2.new(0, 20, 0, 100)
KeybindBtn.Size = UDim2.new(0, 210, 0, 40)
KeybindBtn.Text = ""
local KbCorner = Instance.new("UICorner")
KbCorner.CornerRadius = UDim.new(0, 8)
KbCorner.Parent = KeybindBtn
local KbStroke = Instance.new("UIStroke")
KbStroke.Parent = KeybindBtn
KbStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
KbStroke.Color = Color3.fromRGB(50, 50, 50)

local KbIcon = Instance.new("ImageLabel")
KbIcon.Parent = KeybindBtn
KbIcon.BackgroundTransparency = 1
KbIcon.Position = UDim2.new(0, 10, 0.5, -12)
KbIcon.Size = UDim2.new(0, 24, 0, 24)
KbIcon.Image = "rbxassetid://90854604477523" -- User's keyboard ID
KbIcon.ImageColor3 = Color3.fromRGB(180, 180, 180)

local KbText = Instance.new("TextLabel")
KbText.Parent = KeybindBtn
KbText.BackgroundTransparency = 1
KbText.Position = UDim2.new(0, 45, 0, 0)
KbText.Size = UDim2.new(1, -55, 1, 0)
KbText.Font = Enum.Font.GothamBold
KbText.Text = "F4" -- Tecla Padrão
KbText.TextColor3 = Color3.fromRGB(255, 255, 255)
KbText.TextSize = 14
KbText.TextXAlignment = Enum.TextXAlignment.Left

local FixedMenuTitle = Instance.new("TextLabel")
FixedMenuTitle.Parent = ConfigPanel
FixedMenuTitle.BackgroundTransparency = 1
FixedMenuTitle.Position = UDim2.new(0, 20, 0, 150)
FixedMenuTitle.Size = UDim2.new(0, 200, 0, 20)
FixedMenuTitle.Font = Enum.Font.Gotham
FixedMenuTitle.Text = "Menu Fixo"
FixedMenuTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
FixedMenuTitle.TextSize = 14
FixedMenuTitle.TextXAlignment = Enum.TextXAlignment.Left

local FixedMenuBtn = Instance.new("TextButton")
FixedMenuBtn.Parent = ConfigPanel
FixedMenuBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
FixedMenuBtn.Position = UDim2.new(0, 170, 0, 150)
FixedMenuBtn.Size = UDim2.new(0, 40, 0, 20)
FixedMenuBtn.Text = "OFF"
FixedMenuBtn.Font = Enum.Font.GothamBold
FixedMenuBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
FixedMenuBtn.TextSize = 12
Instance.new("UICorner", FixedMenuBtn).CornerRadius = UDim.new(0, 4)

local isMenuFixed = false
FixedMenuBtn.MouseButton1Click:Connect(function()
    isMenuFixed = not isMenuFixed
    if isMenuFixed then
        FixedMenuBtn.Text = "ON"
        FixedMenuBtn.TextColor3 = Color3.fromRGB(40, 130, 255)
    else
        FixedMenuBtn.Text = "OFF"
        FixedMenuBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
end)

local UserInputService = game:GetService("UserInputService")
local toggleKey = Enum.KeyCode.F4
local isBinding = false
local isMinimized = false

KeybindBtn.MouseButton1Click:Connect(function()
    isBinding = true
    KbText.Text = "Pressione a tecla..."
    KbStroke.Color = Color3.fromRGB(40, 130, 255)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if isBinding and input.UserInputType == Enum.UserInputType.Keyboard then
        toggleKey = input.KeyCode
        KbText.Text = toggleKey.Name
        isBinding = false
        KbStroke.Color = Color3.fromRGB(50, 50, 50)
    elseif not isBinding and input.KeyCode == toggleKey and not gameProcessed then
        isMinimized = not isMinimized
        if isMinimized then
            -- Mágica do Minimizar bem devagar e clean
            TweenService:Create(MainScale, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 0}):Play()
            if configOpen then
                configOpen = false
                TweenService:Create(ConfigPanel, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 0, 1, 0)}):Play()
            end
        else
            -- Mágica do Maximizar
            TweenService:Create(MainScale, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()
        end
    end
end)


-- Lógica de Aba (Abre aumentando o tamanho)
local configOpen = false

ConfigBtn.MouseButton1Click:Connect(function()
    configOpen = not configOpen
    if configOpen then
        -- Abre a aba para 250 de largura
        TweenService:Create(ConfigPanel, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 250, 1, 0)}):Play()
    else
        -- Fecha a aba encolhendo pra 0
        TweenService:Create(ConfigPanel, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 0, 1, 0)}):Play()
    end
end)

-- Variável global para saber se o menu foi fechado e impedir bugs de loading
local isClosed = false

-- Lógica para Fechar a Janela (Total e Real)
CloseBtn.MouseButton1Click:Connect(function()
    if isClosed then return end -- Se já estiver fechando, não faz nada novo
    isClosed = true
    
    -- Fecha escondendo primeiro a config pra ficar chique
    if configOpen then
        local t = TweenService:Create(ConfigPanel, TweenInfo.new(0.2), {Size = UDim2.new(0, 0, 1, 0)})
        t:Play()
        t.Completed:Wait()
    end
    
    -- Garante que o MainWindow existe antes de fazer o Tween pra fora
    if MainWindow then
        local closeTweenMain = TweenService:Create(MainWindow, tweenInfo, {Position = UDim2.new(-1.5, 0, 0.5, 0)}) -- Anima voltando pra esquerda
        closeTweenMain:Play()
        closeTweenMain.Completed:Wait()
    end
    
    -- Fechamento REAL (Deleta completamente da Memória e do CoreGui)
    if ScreenGui then
        ScreenGui:Destroy()
    end
end)

-- 6. Animação de Entrada (Vindo da lateral para o meio)
local goal = {
    Position = UDim2.new(0.5, 0, 0.5, 0)
}
local appearTween = TweenService:Create(MainWindow, tweenInfo, goal)
-- REMOVIDO: appearTween:Play() -> Agora a animação só toca quando o loading terminar!

-- 6. Tela de Loading (Carregamento Animado)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerName = LocalPlayer and LocalPlayer.Name or "Visitante"

local LoadingWindow = Instance.new("Frame")
LoadingWindow.Name = "LoadingWindow"
LoadingWindow.Parent = ScreenGui
LoadingWindow.AnchorPoint = Vector2.new(0.5, 0.5)
LoadingWindow.Position = UDim2.new(0.5, 0, 0.5, 0)
LoadingWindow.Size = UDim2.new(0, 400, 0, 140)
LoadingWindow.BackgroundColor3 = Color3.fromRGB(0, 0, 0) -- O mesmo preto do menu principal
LoadingWindow.BackgroundTransparency = 0.05 -- Mesma transparência translúcida sólida
LoadingWindow.BorderSizePixel = 0

-- Grid de Fundo Leve
local LoadingGrid = Instance.new("ImageLabel")
LoadingGrid.Name = "LoadingGrid"
LoadingGrid.Parent = LoadingWindow
LoadingGrid.BackgroundTransparency = 1
LoadingGrid.Size = UDim2.new(1, 0, 1, 0)
LoadingGrid.Image = "rbxassetid://4996891970" -- Textura Grid super leve
LoadingGrid.ImageTransparency = 0.95 -- Bem fraquinho, só pra dar o charme da malha no fundo
LoadingGrid.ScaleType = Enum.ScaleType.Tile
LoadingGrid.TileSize = UDim2.new(0, 40, 0, 40)

local GridCorner = Instance.new("UICorner")
GridCorner.CornerRadius = UDim.new(0, 16)
GridCorner.Parent = LoadingGrid

local LoadCorner = Instance.new("UICorner")
LoadCorner.CornerRadius = UDim.new(0, 16) -- O mesmo arredondamento de 16 do menu
LoadCorner.Parent = LoadingWindow

local LoadStroke = Instance.new("UIStroke")
LoadStroke.Parent = LoadingWindow
LoadStroke.Color = Color3.fromRGB(40, 40, 40) -- Mesma cor da borda groça
LoadStroke.Thickness = 2 -- Mesma espessura 2
LoadStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local GreetingLabel = Instance.new("TextLabel")
GreetingLabel.Parent = LoadingWindow
GreetingLabel.BackgroundTransparency = 1
GreetingLabel.Position = UDim2.new(0, 0, 0, 20)
GreetingLabel.Size = UDim2.new(1, 0, 0, 25)
GreetingLabel.Font = Enum.Font.GothamMedium
GreetingLabel.Text = "Injetado!"
GreetingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
GreetingLabel.TextSize = 18
GreetingLabel.TextXAlignment = Enum.TextXAlignment.Center

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Parent = LoadingWindow
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0, 0, 0, 50)
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Text = "Carregando API..."
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.TextSize = 14
StatusLabel.TextXAlignment = Enum.TextXAlignment.Center

local ProgressBarBg = Instance.new("Frame")
ProgressBarBg.Parent = LoadingWindow
ProgressBarBg.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
ProgressBarBg.Position = UDim2.new(0, 30, 0, 95)
ProgressBarBg.Size = UDim2.new(1, -110, 0, 8)
ProgressBarBg.BorderSizePixel = 0
local BgCorner = Instance.new("UICorner")
BgCorner.CornerRadius = UDim.new(1, 0)
BgCorner.Parent = ProgressBarBg

local ProgressBarFill = Instance.new("Frame")
ProgressBarFill.Parent = ProgressBarBg
ProgressBarFill.BackgroundColor3 = Color3.fromRGB(40, 130, 255)
ProgressBarFill.Size = UDim2.new(0, 0, 1, 0)
ProgressBarFill.BorderSizePixel = 0
local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = ProgressBarFill

local PercentageLabel = Instance.new("TextLabel")
PercentageLabel.Parent = LoadingWindow
PercentageLabel.BackgroundTransparency = 1
PercentageLabel.Position = UDim2.new(1, -70, 0, 84)
PercentageLabel.Size = UDim2.new(0, 40, 0, 30)
PercentageLabel.Font = Enum.Font.GothamMedium
PercentageLabel.Text = "0%"
PercentageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
PercentageLabel.TextSize = 14
PercentageLabel.TextXAlignment = Enum.TextXAlignment.Right

-- Lógica para simular o carregamento antes de abrir o menu 
task.spawn(function()
    wait(0.5) -- Pausa inicial para o player enxergar a tela
    
    local steps = {
        {percent = 0.35, msg = "Carregando API...", time = 0.8},
        {percent = 0.61, msg = "Carregando assets...", time = 1.0},
        {percent = 0.85, msg = "Injetando dependências...", time = 0.6},
        {percent = 1.00, msg = "Pronto!", time = 0.5}
    }
    
    local startPercentNum = 0
    for _, stepInfo in ipairs(steps) do
        if isClosed then return end -- Se o player fechou no meio do loading, para imediatamente!
        
        StatusLabel.Text = stepInfo.msg
        -- Anima a barra de progresso (barra horizontal crescente)
        TweenService:Create(ProgressBarFill, TweenInfo.new(stepInfo.time, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Size = UDim2.new(stepInfo.percent, 0, 1, 0)}):Play()
        
        -- Gambiarra elegante pra animar o contador de "X%"
        local endPercentNum = math.floor(stepInfo.percent * 100)
        
        for i = startPercentNum, endPercentNum do
            if isClosed then return end -- Cancela se fechou
            PercentageLabel.Text = tostring(i) .. "%"
            wait(stepInfo.time / (endPercentNum - startPercentNum))
        end
        startPercentNum = endPercentNum
    end
    
    if isClosed then return end
    wait(0.3) -- Aguarda um pouco lendo o "Pronto!"
    
    -- Fade out no Loading (Sumir suavemente)
    TweenService:Create(LoadingWindow, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(LoadingGrid, TweenInfo.new(0.5), {ImageTransparency = 1}):Play() -- Some o Grid junto
    TweenService:Create(GreetingLabel, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    TweenService:Create(StatusLabel, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    TweenService:Create(ProgressBarBg, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(ProgressBarFill, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(PercentageLabel, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    TweenService:Create(LoadStroke, TweenInfo.new(0.5), {Transparency = 1}):Play()
    
    if isClosed then return end
    wait(0.5)
    if LoadingWindow then LoadingWindow:Destroy() end -- Apagando o container
    
    -- AGORA SIM o Menu Principal entra na tela (se ainda existir)
    if MainWindow and not isClosed then
        local appearTween = TweenService:Create(MainWindow, tweenInfo, {Position = UDim2.new(0.5, 0, 0.5, 0)})
        appearTween:Play()
    end
end)

-- 7. Sistema de Arrastar Suave (Smooth Dragging - BUG CORRIGIDO)
local UserInputService = game:GetService("UserInputService")

local dragging = false
local dragInput
local dragStart
local startPos

local dragSpeed = 0.12 -- Quanto menor, mais rápido e "grudado"

MainWindow.InputBegan:Connect(function(input)
    if isMenuFixed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainWindow.Position
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

MainWindow.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        local targetPosition = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        
        local dragTween = TweenService:Create(MainWindow, TweenInfo.new(dragSpeed, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position = targetPosition})
        dragTween:Play()
    end
end)

-- ==========================================
-- 8. Sistema de Notificações (Clean e Suave)
-- ==========================================
local NotifScreen = Instance.new("ScreenGui")
NotifScreen.Name = "BielMenuNotifications"
NotifScreen.Parent = CoreGui
NotifScreen.ResetOnSpawn = false
NotifScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local NotifContainer = Instance.new("Frame")
NotifContainer.Name = "Container"
NotifContainer.Parent = NotifScreen
NotifContainer.BackgroundTransparency = 1
NotifContainer.AnchorPoint = Vector2.new(1, 1)
NotifContainer.Position = UDim2.new(1, -20, 1, -20)
NotifContainer.Size = UDim2.new(0, 300, 0, 400)
NotifContainer.ClipsDescendants = false

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.Parent = NotifContainer
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.Padding = UDim.new(0, 10)

getgenv().BielMenu_Notify = function(title, text, duration)
    duration = duration or 5
    
    local NotifWrapper = Instance.new("Frame")
    NotifWrapper.Name = "Wrapper"
    NotifWrapper.BackgroundTransparency = 1
    NotifWrapper.Size = UDim2.new(1, 0, 0, 60)
    NotifWrapper.Parent = NotifContainer
    
    local NotifFrame = Instance.new("Frame")
    NotifFrame.Name = "Notification"
    NotifFrame.Size = UDim2.new(1, 0, 1, 0)
    NotifFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    NotifFrame.BorderSizePixel = 0
    NotifFrame.Position = UDim2.new(1, 50, 0, 0)
    NotifFrame.BackgroundTransparency = 1
    
    local NCorner = Instance.new("UICorner")
    NCorner.CornerRadius = UDim.new(0, 6)
    NCorner.Parent = NotifFrame
    
    local NStroke = Instance.new("UIStroke")
    NStroke.Parent = NotifFrame
    NStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    NStroke.Color = Color3.fromRGB(35, 35, 35)
    NStroke.Transparency = 1
    
    local Indicator = Instance.new("Frame")
    Indicator.Parent = NotifFrame
    Indicator.BackgroundColor3 = Color3.fromRGB(40, 130, 255)
    Indicator.BorderSizePixel = 0
    Indicator.Position = UDim2.new(0, -2, 0, 10)
    Indicator.Size = UDim2.new(0, 4, 0, 40)
    Indicator.BackgroundTransparency = 1
    local ICorner = Instance.new("UICorner")
    ICorner.CornerRadius = UDim.new(1, 0)
    ICorner.Parent = Indicator
    
    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Parent = NotifFrame
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.new(0, 15, 0, 12)
    TitleLbl.Size = UDim2.new(1, -20, 0, 14)
    TitleLbl.Font = Enum.Font.GothamMedium
    TitleLbl.Text = title or "Notificação"
    TitleLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
    TitleLbl.TextSize = 13
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.TextTransparency = 1
    
    local DescLbl = Instance.new("TextLabel")
    DescLbl.Parent = NotifFrame
    DescLbl.BackgroundTransparency = 1
    DescLbl.Position = UDim2.new(0, 15, 0, 30)
    DescLbl.Size = UDim2.new(1, -20, 0, 16)
    DescLbl.Font = Enum.Font.GothamBold
    DescLbl.Text = text or "Mensagem..."
    DescLbl.TextColor3 = Color3.fromRGB(245, 245, 245)
    DescLbl.TextSize = 14
    DescLbl.TextXAlignment = Enum.TextXAlignment.Left
    DescLbl.TextTransparency = 1
    
    NotifFrame.Parent = NotifWrapper
    
    local tInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    TweenService:Create(NotifFrame, tInfo, {Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.05}):Play()
    TweenService:Create(NStroke, tInfo, {Transparency = 0}):Play()
    TweenService:Create(Indicator, tInfo, {BackgroundTransparency = 0}):Play()
    TweenService:Create(TitleLbl, tInfo, {TextTransparency = 0}):Play()
    TweenService:Create(DescLbl, tInfo, {TextTransparency = 0}):Play()
    
    task.spawn(function()
        task.wait(duration)
        local exitInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        TweenService:Create(NotifFrame, exitInfo, {Position = UDim2.new(1, 20, 0, 0), BackgroundTransparency = 1}):Play()
        TweenService:Create(NStroke, exitInfo, {Transparency = 1}):Play()
        TweenService:Create(Indicator, exitInfo, {BackgroundTransparency = 1}):Play()
        TweenService:Create(TitleLbl, exitInfo, {TextTransparency = 1}):Play()
        TweenService:Create(DescLbl, exitInfo, {TextTransparency = 1}):Play()
        
        task.wait(0.4)
        TweenService:Create(NotifWrapper, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 0)}):Play()
        task.wait(0.3)
        NotifWrapper:Destroy()
    end)
end

-- Teste rápido pra ele ver em ação!
task.spawn(function()
    task.wait(3.5)
    if getgenv().BielMenu_Notify then
        getgenv().BielMenu_Notify("Notificação", "Base UI Injetada com Sucesso!", 5)
        task.wait(0.6)
        getgenv().BielMenu_Notify("Notificação", "Sistemas Carregados!", 4)
    end
end)

-- ==========================================
-- 9. SISTEMA DE ESP ROBUSTO (SEM BUGS)
-- ==========================================
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local esp_objects = {}

local function createDrawing(class, props)
    local drawing = Drawing.new(class)
    for k, v in pairs(props) do
        drawing[k] = v
    end
    return drawing
end

local function applyESP(plr)
    if esp_objects[plr] then return end
    
    local d = {}
    d.BoxOutline = createDrawing("Square", {Thickness = 1.5, Color = ThemeColor, Transparency = 1, Filled = false, ZIndex = 1})
    d.BoxFill = createDrawing("Square", {Color = Color3.fromRGB(0, 0, 0), Transparency = 0.2, Filled = true, ZIndex = -1})
    d.Name = createDrawing("Text", {Size = 14, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255), ZIndex = 2})
    d.Distance = createDrawing("Text", {Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(200, 200, 200), ZIndex = 2})
    
    esp_objects[plr] = d
end

local function removeESP(plr)
    if esp_objects[plr] then
        for k, v in pairs(esp_objects[plr]) do
            v:Remove()
        end
        esp_objects[plr] = nil
    end
end

for _, plr in pairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then applyESP(plr) end
end
Players.PlayerAdded:Connect(applyESP)
Players.PlayerRemoving:Connect(removeESP)

-- ==========================================
-- RENDER LOOP (ESP E AIMBOT FOV)
-- ==========================================
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Thickness = 2
FOVCircle.Filled = false
FOVCircle.Transparency = 0.1

local CurrentAimbotTarget = nil

local function smoothLookAt(targetPos, lerpFactor)
    local lookVector = (targetPos - Camera.CFrame.Position).Unit
    local targetCFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + lookVector)
    Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, lerpFactor)
end

local function calculateTransparency(distance, maxDist)
    local maxTransparency = AimConfig.FovOpacity / 10 -- Converte Opacity 1-10 pra alpha 0.1-1.0
    local transparency = (1 - (distance / maxDist)) * maxTransparency
    return transparency
end

local function getClosestPlayerInFOV(trg_part)
    local nearest = nil
    local last = AimConfig.FovRadius
    local playerMousePos = Vector2.new(Mouse.X, Mouse.Y + 36)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if char and hum and hum.Health > 0 then
                if not AimConfig.TargetDeads and hum.Health <= 0 then continue end
                if AimConfig.VisibleCheck then
                    -- Raycast check
                    local partInfo = char:FindFirstChild(trg_part)
                    if partInfo then
                        local ray = Ray.new(Camera.CFrame.Position, (partInfo.Position - Camera.CFrame.Position).Unit * AimConfig.MaxDistance)
                        local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, char})
                        if hit then continue end
                    end
                end
                
                local part = char:FindFirstChild(trg_part)
                if part then
                    local distToPlayer = (Camera.CFrame.Position - part.Position).Magnitude
                    if distToPlayer <= AimConfig.MaxDistance then
                        local ePos, isVisible = Camera:WorldToViewportPoint(part.Position)
                        local distance = (Vector2.new(ePos.x, ePos.y) - playerMousePos).Magnitude
                        
                        if distance < last and isVisible then
                            last = distance
                            nearest = player
                        end
                    end
                end
            end
        end
    end
    
    return nearest, last
end



RunService.RenderStepped:Connect(function()
    -- ==========================================
    -- LÓGICA DE EXPLOITS (Real Time)
    -- ==========================================
    if ExploitConfig and LocalPlayer.Character then
        local char = LocalPlayer.Character
        local hum = char:FindFirstChild("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")

        if hum and root and hum.Health > 0 then
            -- Jump Power / Inf Jump
            if ExploitConfig.JumpInf then
                hum.UseJumpPower = true
                hum.JumpPower = ExploitConfig.JumpPower
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end

            -- Speed Hack
            if ExploitConfig.Speed then
                hum.WalkSpeed = ExploitConfig.SpeedValue
            else
                if hum.WalkSpeed > 50 then hum.WalkSpeed = 16 end
            end

            -- Fly Hack
            if ExploitConfig.Fly then
                local bg = root:FindFirstChild("FlyGyro")
                local bv = root:FindFirstChild("FlyVelocity")
                if not bg then
                    bg = Instance.new("BodyGyro", root)
                    bg.Name = "FlyGyro"
                    bg.P = 9e4
                    bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
                    bg.cframe = root.CFrame
                end
                if not bv then
                    bv = Instance.new("BodyVelocity", root)
                    bv.Name = "FlyVelocity"
                    bv.velocity = Vector3.new(0, 0.1, 0)
                    bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
                end
                
                hum.PlatformStand = true
                bg.cframe = workspace.CurrentCamera.CoordinateFrame
                
                local moveDir = Vector3.new(0,0,0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + workspace.CurrentCamera.CoordinateFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - workspace.CurrentCamera.CoordinateFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - workspace.CurrentCamera.CoordinateFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + workspace.CurrentCamera.CoordinateFrame.RightVector end
                
                bv.velocity = moveDir * ExploitConfig.FlySpeed
            else
                if hum.PlatformStand then hum.PlatformStand = false end
                local bg = root:FindFirstChild("FlyGyro")
                local bv = root:FindFirstChild("FlyVelocity")
                if bg then bg:Destroy() end
                if bv then bv:Destroy() end
            end

            -- Spin Bot
            if ExploitConfig.Spin then
                local bp = root:FindFirstChild("SpinBotBody")
                if not bp then
                    bp = Instance.new("BodyAngularVelocity")
                    bp.Name = "SpinBotBody"
                    bp.MaxTorque = Vector3.new(0, math.huge, 0)
                    bp.Parent = root
                end
                bp.AngularVelocity = Vector3.new(0, ExploitConfig.SpinSpeed, 0)
            end
        end
    end

    if not ESPConfig then return end
    
    -- Desenhando FOV do Aimbot na Tela
    local mousePos = Vector2.new(Mouse.X, Mouse.Y + 36)
    
    if AimConfig.ShowFov then
        FOVCircle.Visible = true
        FOVCircle.Radius = AimConfig.FovRadius
        FOVCircle.Color = AimConfig.FovColor
        FOVCircle.Thickness = AimConfig.FovThickness
        FOVCircle.Position = mousePos
    else
        FOVCircle.Visible = false
    end
    
    local espMaster = ESPConfig and ESPConfig.Master
    for plr, obj in pairs(esp_objects) do
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChild("Humanoid")
        
        if espMaster and plr ~= LocalPlayer and root and hum and hum.Health > 0 then
            local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)
            
            if onScreen then
                local head = char:FindFirstChild("Head")
                if head then
                    local headPos, headVis = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local legPos, legVis = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                    
                    if headVis and legVis then
                        local height = legPos.Y - headPos.Y -- Y cresce pra baixo em Viewport
                        local width = height / 1.5 -- Proporção clássica do corpo
                        local dist = (Camera.CFrame.Position - root.Position).Magnitude
                        
                        local currentESPColor = ESPConfig.Color
                        
                        -- Box 2D
                        if ESPConfig.Box then
                            -- Position x baseada em rootPos pra n ficar torto se a cabeça estiver virada
                            local boxX = rootPos.X - (width / 2)
                            local boxY = headPos.Y
                            
                            obj.BoxOutline.Size = Vector2.new(width, height)
                            obj.BoxOutline.Position = Vector2.new(boxX, boxY)
                            obj.BoxOutline.Color = currentESPColor
                            if not obj.BoxOutline.Visible then obj.BoxOutline.Visible = true end
                            
                            obj.BoxFill.Size = Vector2.new(width, height)
                            obj.BoxFill.Position = Vector2.new(boxX, boxY)
                            if not obj.BoxFill.Visible then obj.BoxFill.Visible = true end
                        else
                            if obj.BoxOutline.Visible then obj.BoxOutline.Visible = false end
                            if obj.BoxFill.Visible then obj.BoxFill.Visible = false end
                        end
                        
                        -- Nome e Distância formatados
                        local bottomTextY = legPos.Y + 5
                        
                        if ESPConfig.NickName then
                            local pName = plr.DisplayName ~= plr.Name and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
                            if ESPConfig.Distance then
                                pName = pName .. " - " .. math.floor(dist) .. "m"
                            end
                            obj.Name.Text = pName
                            obj.Name.Color = currentESPColor
                            obj.Name.Position = Vector2.new(headPos.X, headPos.Y - 20)
                            if not obj.Name.Visible then obj.Name.Visible = true end
                        else
                            if obj.Name.Visible then obj.Name.Visible = false end
                        end
                        
                        -- Se NickName estiver desativado mas Distance ativado, mostra a Distância sozinha no lugar do tool
                        if ESPConfig.Distance and not ESPConfig.NickName then
                            obj.Distance.Text = math.floor(dist) .. "m"
                            obj.Distance.Position = Vector2.new(legPos.X, bottomTextY)
                            if not obj.Distance.Visible then obj.Distance.Visible = true end
                        else
                            if obj.Distance.Visible then obj.Distance.Visible = false end
                        end
                    else
                        -- Not fully visible (Head/Legs)
                        if obj.BoxOutline.Visible then obj.BoxOutline.Visible = false end
                        if obj.BoxFill.Visible then obj.BoxFill.Visible = false end
                        if obj.Name.Visible then obj.Name.Visible = false end
                        if obj.Distance.Visible then obj.Distance.Visible = false end
                    end
                else
                    -- No Head
                    if obj.BoxOutline.Visible then obj.BoxOutline.Visible = false end
                    if obj.BoxFill.Visible then obj.BoxFill.Visible = false end
                    if obj.Name.Visible then obj.Name.Visible = false end
                    if obj.Distance.Visible then obj.Distance.Visible = false end
                end
            else
                -- Off-screen
                if obj.BoxOutline.Visible then obj.BoxOutline.Visible = false end
                if obj.BoxFill.Visible then obj.BoxFill.Visible = false end
                if obj.Name.Visible then obj.Name.Visible = false end
                if obj.Distance.Visible then obj.Distance.Visible = false end
            end
        else
            -- Dead or disconnected or not ESPMaster
            if obj.BoxOutline.Visible then obj.BoxOutline.Visible = false end
            if obj.BoxFill.Visible then obj.BoxFill.Visible = false end
            if obj.Name.Visible then obj.Name.Visible = false end
            if obj.Distance.Visible then obj.Distance.Visible = false end
        end
    end

    -- ==========================================
    -- LÓGICA DO AIMBOT (NOVA BASE INTEGRADA)
    -- ==========================================
    if AimConfig.Enabled then
        -- Mapeia Smoothness do Menu (1 a 10) para Lerp (0.02 a 0.20)
        -- Menu: 1 = Suave/Leve (0.02), 10 = Rápido/Pesadão (0.20)
        local lerpFactor = math.clamp((AimConfig.Smoothness / 10) * 0.2, 0.02, 0.3)
        
        local validLocked = false
        local distMouseLocked = math.huge
        
        if CurrentAimbotTarget and CurrentAimbotTarget.Character then
            local char = CurrentAimbotTarget.Character
            local hum = char:FindFirstChild("Humanoid")
            local targetPart = char:FindFirstChild(AimConfig.TargetBone) or char:FindFirstChild("Head")
            
            if hum and hum.Health > 0 and targetPart then
                local pos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                local distToMouse = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                local distToPlayer = (Camera.CFrame.Position - targetPart.Position).Magnitude
                
                if onScreen and distToPlayer <= AimConfig.MaxDistance and distToMouse <= (AimConfig.FovRadius + 20) then
                    validLocked = true
                    distMouseLocked = distToMouse
                end
            end
        end
        
        if not validLocked then
            local newTarget, dist = getClosestPlayerInFOV(AimConfig.TargetBone)
            CurrentAimbotTarget = newTarget
            distMouseLocked = dist or math.huge
        end
        
        if CurrentAimbotTarget and CurrentAimbotTarget.Character then
            local targetPart = CurrentAimbotTarget.Character:FindFirstChild(AimConfig.TargetBone) or CurrentAimbotTarget.Character:FindFirstChild("Head")
            if targetPart then
                -- O Aimbot puxando de fato usando a Base do usuario
                smoothLookAt(targetPart.Position, lerpFactor)
                
                if AimConfig.ShowFov then
                    FOVCircle.Transparency = calculateTransparency(distMouseLocked, AimConfig.FovRadius)
                end
            end
        else
            if AimConfig.ShowFov then
                FOVCircle.Transparency = AimConfig.FovOpacity / 10
            end
        end
    else
        CurrentAimbotTarget = nil
        if FOVCircle.Visible then
            FOVCircle.Transparency = AimConfig.FovOpacity / 10
        end
    end
end)
