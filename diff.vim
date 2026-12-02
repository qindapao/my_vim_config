
" =====================File: diff.vim {======================= 对比相关 ================================================

" ----------------------------------------------------------------------------

" Use the internal diff if available.
" Otherwise use the special 'diffexpr' for Windows.
if &diffopt !~# 'internal'
    set diffexpr=MyDiff()
endif
function MyDiff()
    let opt = '-a --binary '
    if &diffopt =~ 'icase' | let opt = opt . '-i ' | endif
    if &diffopt =~ 'iwhite' | let opt = opt . '-b ' | endif
    let arg1 = v:fname_in
    if arg1 =~ ' ' | let arg1 = '"' . arg1 . '"' | endif
    let arg1 = substitute(arg1, '!', '\!', 'g')
    let arg2 = v:fname_new
    if arg2 =~ ' ' | let arg2 = '"' . arg2 . '"' | endif
    let arg2 = substitute(arg2, '!', '\!', 'g')
    let arg3 = v:fname_out
    if arg3 =~ ' ' | let arg3 = '"' . arg3 . '"' | endif
    let arg3 = substitute(arg3, '!', '\!', 'g')
    if $VIMRUNTIME =~ ' '
        if &sh =~ '\<cmd'
            if empty(&shellxquote)
                let l:shxq_sav = ''
                set shellxquote&
            endif
            let cmd = '"' . $VIMRUNTIME . '\diff"'
        else
            let cmd = substitute($VIMRUNTIME, ' ', '" ', '') . '\diff"'
        endif
    else
        let cmd = $VIMRUNTIME . '\diff'
    endif
    let cmd = substitute(cmd, '!', '\!', 'g')
    silent execute '!' . cmd . ' ' . opt . arg1 . ' ' . arg2 . ' > ' . arg3
    if exists('l:shxq_sav')
        let &shellxquote=l:shxq_sav
    endif
endfunction

" ----------------------------------------------------------------------------

function! GitDiff(spec)
    vertical new
    setlocal bufhidden=wipe buftype=nofile nobuflisted noswapfile
    let cmd = "++edit #"
    if len(a:spec)
        let cmd = printf('!git -C %s show %s:./%s', shellescape(expand('#:p:h'), 1), a:spec, shellescape(expand('#:t'), 1))
    endif
    execute "read " . cmd
    silent 0d_
    diffthis
    wincmd p
    diffthis
endfunction
command! -nargs=? Diff call GitDiff(<q-args>)

" ----------------------------------------------------------------------------
" 9.2：inline:char / indent-heuristic 已是默认值，不用再设
" 只保留 histogram；不要用 linematch:60：
"   - 它会把 hunk 切得很碎，产生大量 filler 色块
"   - 代码 review 需要的是连续 hunk，不是逐行配对
if has('patch-9.2.0')
    set diffopt=internal,algorithm:histogram,closeoff
else
    set diffopt=internal,closeoff
endif

" 可选：hunk 上下文从 6 行收紧到 3 行，review 更紧凑
" set diffopt+=context:3

" filler 默认打开：大段新增/删除时左右保持对齐。
" 需要紧凑查看时用 <leader>dF 关闭。
set diffopt+=filler

" 代码 diff 默认 nowrap，避免长行把 diff 行高拉乱。
autocmd OptionSet diff if &diff | setlocal nowrap | endif

" filler 按需开关：大段新增/删除时对齐，平时保持紧凑。
" 这里显式用 <Space>：diff.vim 比 mapleader 的设置先加载。
nnoremap <Space>df :set diffopt+=filler<CR>:diffupdate<CR>
nnoremap <Space>dF :set diffopt-=filler<CR>:diffupdate<CR>

" schellar 的 DiffAdd 只设了 cterm，DiffChange/DiffDelete 直接用 Normal 色，
" 在 GUI diff 里会出现整块色块、文字不可读；这里统一覆盖成可读的前景/背景。
" ColorScheme 事件确保切主题后仍然生效。
function! s:SetDiffColors()
    highlight DiffAdd    guifg=#103010 guibg=#b7e4b7 ctermfg=0 ctermbg=10 gui=NONE cterm=NONE
    highlight DiffChange guifg=#3a3000 guibg=#fff2b3 ctermfg=0 ctermbg=11 gui=NONE cterm=NONE
    highlight DiffDelete guifg=#4a1010 guibg=#ffd6d6 ctermfg=0 ctermbg=9  gui=NONE cterm=NONE
    highlight DiffText   guifg=#000000 guibg=#ffcc66 ctermfg=0 ctermbg=11 gui=NONE cterm=NONE
endfunction

augroup DiffColors
    autocmd!
    autocmd ColorScheme * call s:SetDiffColors()
augroup END

call s:SetDiffColors()

" =====================File: diff.vim }======================= 对比相关 ================================================

