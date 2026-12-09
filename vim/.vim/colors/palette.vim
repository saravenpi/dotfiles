set background=dark
hi clear
if exists("syntax_on")
  syntax reset
endif
let g:colors_name = "palette"

hi Normal guifg=#e6e1e3 guibg=#161218 ctermfg=15 ctermbg=NONE
hi Comment guifg=#726b73 guibg=NONE ctermfg=8 ctermbg=NONE gui=italic cterm=italic
hi Constant guifg=#e49981 guibg=NONE ctermfg=3 ctermbg=NONE
hi String guifg=#73b8a8 guibg=NONE ctermfg=2 ctermbg=NONE
hi Number guifg=#e49981 guibg=NONE ctermfg=3 ctermbg=NONE
hi Boolean guifg=#e49981 guibg=NONE ctermfg=3 ctermbg=NONE
hi Identifier guifg=#e6e1e3 guibg=NONE ctermfg=15 ctermbg=NONE
hi Function guifg=#92acdb guibg=NONE ctermfg=4 ctermbg=NONE
hi Statement guifg=#bf9fd4 guibg=NONE ctermfg=5 ctermbg=NONE
hi Operator guifg=#70b7b7 guibg=NONE ctermfg=6 ctermbg=NONE
hi PreProc guifg=#70b7b7 guibg=NONE ctermfg=6 ctermbg=NONE
hi Type guifg=#e49981 guibg=NONE ctermfg=3 ctermbg=NONE
hi Special guifg=#92acdb guibg=NONE ctermfg=4 ctermbg=NONE
hi Underlined guifg=NONE guibg=NONE ctermfg=NONE ctermbg=NONE gui=underline cterm=underline
hi Todo guifg=#e49981 guibg=#161218 ctermfg=3 ctermbg=NONE gui=bold cterm=bold
hi Error guifg=#e39792 guibg=#161218 ctermfg=1 ctermbg=NONE
hi WarningMsg guifg=#e49981 guibg=NONE ctermfg=3 ctermbg=NONE
hi LineNr guifg=#726b73 guibg=NONE ctermfg=8 ctermbg=NONE
hi CursorLineNr guifg=#e39792 guibg=NONE ctermfg=1 ctermbg=NONE gui=bold cterm=bold
hi CursorLine guifg=NONE guibg=#231e24 ctermfg=NONE ctermbg=0
hi ColorColumn guifg=NONE guibg=#726b73 ctermfg=NONE ctermbg=8
hi Visual guifg=#161218 guibg=#e39792 ctermfg=0 ctermbg=1
hi Search guifg=#161218 guibg=#e49981 ctermfg=0 ctermbg=3
hi IncSearch guifg=#161218 guibg=#e39792 ctermfg=0 ctermbg=1
hi Pmenu guifg=#e6e1e3 guibg=#231e24 ctermfg=15 ctermbg=0
hi PmenuSel guifg=#161218 guibg=#e39792 ctermfg=0 ctermbg=1
hi PmenuSbar guifg=NONE guibg=#231e24 ctermfg=NONE ctermbg=0
hi PmenuThumb guifg=NONE guibg=#726b73 ctermfg=NONE ctermbg=8
hi StatusLine guifg=#e6e1e3 guibg=#231e24 ctermfg=15 ctermbg=0
hi StatusLineNC guifg=#726b73 guibg=#161218 ctermfg=8 ctermbg=NONE
hi VertSplit guifg=#726b73 guibg=NONE ctermfg=8 ctermbg=NONE
hi TabLine guifg=#726b73 guibg=#161218 ctermfg=8 ctermbg=NONE gui=underline cterm=underline
hi TabLineSel guifg=#e6e1e3 guibg=#231e24 ctermfg=15 ctermbg=0 gui=bold cterm=bold
hi TabLineFill guifg=NONE guibg=#161218 ctermfg=NONE ctermbg=NONE
hi Folded guifg=#726b73 guibg=#231e24 ctermfg=8 ctermbg=0
hi SignColumn guifg=#726b73 guibg=#161218 ctermfg=8 ctermbg=NONE
hi Question guifg=#73b8a8 guibg=NONE ctermfg=2 ctermbg=NONE gui=bold cterm=bold
hi MoreMsg guifg=#73b8a8 guibg=NONE ctermfg=2 ctermbg=NONE
hi ModeMsg guifg=#e6e1e3 guibg=NONE ctermfg=15 ctermbg=NONE gui=bold cterm=bold
hi NonText guifg=#726b73 guibg=NONE ctermfg=8 ctermbg=NONE
hi SpecialKey guifg=#726b73 guibg=NONE ctermfg=8 ctermbg=NONE
hi Whitespace guifg=#726b73 guibg=NONE ctermfg=8 ctermbg=NONE
hi MatchParen guifg=#e39792 guibg=NONE ctermfg=1 ctermbg=NONE gui=bold,underline cterm=bold,underline
hi DiffAdd guifg=#161218 guibg=#73b8a8 ctermfg=0 ctermbg=2
hi DiffChange guifg=#e6e1e3 guibg=#231e24 ctermfg=15 ctermbg=0
hi DiffDelete guifg=#161218 guibg=#e39792 ctermfg=0 ctermbg=1
hi DiffText guifg=#161218 guibg=#e49981 ctermfg=0 ctermbg=3 gui=bold cterm=bold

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
