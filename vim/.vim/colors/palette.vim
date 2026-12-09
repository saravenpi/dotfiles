set background=dark
hi clear
if exists("syntax_on")
  syntax reset
endif
let g:colors_name = "palette"

hi Normal guifg=#e8e1e2 guibg=#191114 ctermfg=15 ctermbg=NONE
hi Comment guifg=#766a6e guibg=NONE ctermfg=8 ctermbg=NONE gui=italic cterm=italic
hi Constant guifg=#c5a85f guibg=NONE ctermfg=3 ctermbg=NONE
hi String guifg=#88b78a guibg=NONE ctermfg=2 ctermbg=NONE
hi Number guifg=#c5a85f guibg=NONE ctermfg=3 ctermbg=NONE
hi Boolean guifg=#c5a85f guibg=NONE ctermfg=3 ctermbg=NONE
hi Identifier guifg=#e8e1e2 guibg=NONE ctermfg=15 ctermbg=NONE
hi Function guifg=#82b1d4 guibg=NONE ctermfg=4 ctermbg=NONE
hi Statement guifg=#bf9fd4 guibg=NONE ctermfg=5 ctermbg=NONE
hi Operator guifg=#71b7b2 guibg=NONE ctermfg=6 ctermbg=NONE
hi PreProc guifg=#71b7b2 guibg=NONE ctermfg=6 ctermbg=NONE
hi Type guifg=#c5a85f guibg=NONE ctermfg=3 ctermbg=NONE
hi Special guifg=#82b1d4 guibg=NONE ctermfg=4 ctermbg=NONE
hi Underlined guifg=NONE guibg=NONE ctermfg=NONE ctermbg=NONE gui=underline cterm=underline
hi Todo guifg=#c5a85f guibg=#191114 ctermfg=3 ctermbg=NONE gui=bold cterm=bold
hi Error guifg=#ff888a guibg=#191114 ctermfg=1 ctermbg=NONE
hi WarningMsg guifg=#c5a85f guibg=NONE ctermfg=3 ctermbg=NONE
hi LineNr guifg=#766a6e guibg=NONE ctermfg=8 ctermbg=NONE
hi CursorLineNr guifg=#ffb7d9 guibg=NONE ctermfg=9 ctermbg=NONE gui=bold cterm=bold
hi CursorLine guifg=NONE guibg=#261d20 ctermfg=NONE ctermbg=0
hi ColorColumn guifg=NONE guibg=#766a6e ctermfg=NONE ctermbg=8
hi Visual guifg=#191114 guibg=#ffb7d9 ctermfg=0 ctermbg=9
hi Search guifg=#191114 guibg=#c5a85f ctermfg=0 ctermbg=3
hi IncSearch guifg=#191114 guibg=#ffb7d9 ctermfg=0 ctermbg=9
hi Pmenu guifg=#e8e1e2 guibg=#261d20 ctermfg=15 ctermbg=0
hi PmenuSel guifg=#191114 guibg=#ffb7d9 ctermfg=0 ctermbg=9
hi PmenuSbar guifg=NONE guibg=#261d20 ctermfg=NONE ctermbg=0
hi PmenuThumb guifg=NONE guibg=#766a6e ctermfg=NONE ctermbg=8
hi StatusLine guifg=#e8e1e2 guibg=#261d20 ctermfg=15 ctermbg=0
hi StatusLineNC guifg=#766a6e guibg=#191114 ctermfg=8 ctermbg=NONE
hi VertSplit guifg=#766a6e guibg=NONE ctermfg=8 ctermbg=NONE
hi TabLine guifg=#766a6e guibg=#191114 ctermfg=8 ctermbg=NONE gui=underline cterm=underline
hi TabLineSel guifg=#e8e1e2 guibg=#261d20 ctermfg=15 ctermbg=0 gui=bold cterm=bold
hi TabLineFill guifg=NONE guibg=#191114 ctermfg=NONE ctermbg=NONE
hi Folded guifg=#766a6e guibg=#261d20 ctermfg=8 ctermbg=0
hi SignColumn guifg=#766a6e guibg=#191114 ctermfg=8 ctermbg=NONE
hi Question guifg=#88b78a guibg=NONE ctermfg=2 ctermbg=NONE gui=bold cterm=bold
hi MoreMsg guifg=#88b78a guibg=NONE ctermfg=2 ctermbg=NONE
hi ModeMsg guifg=#e8e1e2 guibg=NONE ctermfg=15 ctermbg=NONE gui=bold cterm=bold
hi NonText guifg=#766a6e guibg=NONE ctermfg=8 ctermbg=NONE
hi SpecialKey guifg=#766a6e guibg=NONE ctermfg=8 ctermbg=NONE
hi Whitespace guifg=#766a6e guibg=NONE ctermfg=8 ctermbg=NONE
hi MatchParen guifg=#ffb7d9 guibg=NONE ctermfg=9 ctermbg=NONE gui=bold,underline cterm=bold,underline
hi DiffAdd guifg=#191114 guibg=#88b78a ctermfg=0 ctermbg=2
hi DiffChange guifg=#e8e1e2 guibg=#261d20 ctermfg=15 ctermbg=0
hi DiffDelete guifg=#191114 guibg=#ff888a ctermfg=0 ctermbg=1
hi DiffText guifg=#191114 guibg=#c5a85f ctermfg=0 ctermbg=3 gui=bold cterm=bold

hi! link Character String
hi! link Float Number
hi! link Conditional Statement
hi! link Repeat Statement
hi! link Label Statement
hi! link Keyword Statement
hi! link Exception Statement
hi! link Include PreProc
hi! link Define PreProc
hi! link Macro PreProc
hi! link PreCondit PreProc
hi! link StorageClass Type
hi! link Structure Type
hi! link Typedef Type
hi! link SpecialChar Special
hi! link Tag Special
hi! link Delimiter Special
hi! link SpecialComment Comment
hi! link CursorColumn CursorLine
hi! link FoldColumn SignColumn
hi! link WildMenu PmenuSel
