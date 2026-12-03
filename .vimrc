" ==================================================================================================
" vim 基础配置：默认显式行号 + 字符编码 + 语法高亮 + 常用优化
" ==================================================================================================

" 开启语法高亮
syntax enable
syntax on

" 显示行号
set number

" 统一字符编码
set encoding=utf-8
let &termencoding=&encoding
set termencoding=utf-8
set fileencodings=utf-8,gbk,gb2312,gb18030,latin-1

" 自动缩进 & 智能缩进
set autoindent
set smartindent

" Tab设置为4个空格，规范代码格式
set tabstop=4
set shiftwidth=4
set expandtab
set softtabstop=4

" 搜索设置：高亮结果、实时匹配、忽略大小写智能识别
set hlsearch
set incsearch
set ignorecase
set smartcase

" 高亮当前行，方便定位光标
set cursorline

" 括号自动匹配高亮
set showmatch

" 永远显示状态栏，右下角显示光标位置
set laststatus=2
set ruler

" 底部显示正在输入的命令
set showcmd

" 显示当前模式 - 清楚知道当前处于哪种状态
set showmode

" 开启鼠标支持（终端/VimGUI都可用）
set mouse=a

" 设置一行最大长度
set textwidth=100
set colorcolumn=100

" 不生成冗余备份文件（.swp / .bak）
set nobackup
set nowritebackup
set noundofile

" 代码自动换行，不拆单词
set wrap
set linebreak

" 光标上下保留5行空白，不贴边
set scrolloff=5

" 命令历史记录条数
set history=1000

" 命令行补全菜单
set wildmenu
set wildmode=longest,list

" 文件被外部修改时自动刷新
set autoread

" 代码折叠
set foldmethod=indent
set foldlevel=99
