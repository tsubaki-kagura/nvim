-- 开启行号和相对行号
vim.o.number = true
vim.o.relativenumber = true

-- 关闭文本折行
vim.o.wrap = false

-- 配置默认缩进宽度
vim.o.tabstop = 4 -- <tab> 的渲染宽度
vim.o.softtabstop = -1 -- insert 模式下的缩进宽度(值为负数时, 将使用 shiftwidth 的值)
vim.o.shiftwidth = 0 -- normal 模式下的缩进宽度(值为 0 时, 将使用 tabstop 的值)

-- 开启 normal 模式下的缩进宽度对齐
vim.o.shiftround = true

-- 开启insert 模式下的 <tab> 展开(已有 <tab> 不做处理)
vim.o.expandtab = true

-- 开启新窗口生成于下方/右侧
vim.o.splitbelow = true
vim.o.splitright = true

-- 配置新窗口生成时尽量减少原窗口视口的跳动
vim.o.splitkeep = 'screen'

-- 配置视口滚动时光标与视口边缘间的距离
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8

-- 配置快捷键等待时长和空转事件响应时长
vim.o.timeoutlen = 250
vim.o.updatetime = 250

-- 配置"垂直标尺"限定宽度并开启光标行高亮
vim.o.colorcolumn = '100'
vim.o.cursorline = true

-- 开启重做文件支持, 以实现撤销持久化
vim.o.undofile = true

-- 开启搜索忽略大小写(若输入包含大写字母则不忽略大小写)
vim.o.ignorecase = true
vim.o.smartcase = true

-- 配置补全菜单样式
vim.o.pumheight = 10
vim.o.pumborder = 'rounded'

-- 配置 insert 模式下的补全行为
vim.o.completeopt = 'menuone,noselect,popup'
vim.o.infercase = true -- 根据已输入的文本预测补全文本大小写(需开启 ignorecase)

-- 配置 command 模式下的补全行为
vim.o.wildmode = 'longest,full'

-- 配置报告行数修改的阈值
vim.o.report = 0

-- 开启退出保存确认
vim.o.confirm = true

-- 开启空白字符显示并配置其样式
vim.o.list = true
vim.o.listchars = 'tab: ,trail:•'

-- 配置缓冲区末尾的占位填充符
vim.o.fillchars = 'eob: '

-- 配置浮窗边框样式
vim.o.winborder = 'rounded'

-- 配置 checkhealth 界面使用浮窗显示
vim.g.health = { style = 'float' }
