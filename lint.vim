
" =====================File: lint.vim {======================= 语法检查 ================================================

" 注意coc.nvim插件也有语法检查功能(某些情况下也需要关闭,比如调试)
" 关闭
" :CocCommand eslint.disable
" 打开
" :CocCommand eslint.enable
" 如果上面的命令没有效果，可以直接关闭coc整个插件
" :CocDisable
" 要重新打开,使用
" CocEnable

" dense-analysis/ale {

function! s:ApplyALEForFiletype()
    " Only disable ALE for the configured filetypes, and only in this buffer.
    " Never call ALEEnable here: ALEDisable is global, so enabling ALE for any
    " other filetype would undo a manual :ALEDisable.
    if index(g:ale_disabled_filetypes, &filetype) >= 0
        let b:ale_enabled = 0
    endif
endfunction


" 保存的时候不要自动检查
let g:ale_lint_on_save = 0
" 定义需要禁用 ALE 的文件类型列表
let g:ale_disabled_filetypes = ['markdown', 'asciidocx', 'asciidoc', 'adoc', 'text', 'txt', 'zim', 'sh', 'bash']
" 每次打开文件时，只对当前 buffer 应用禁用列表，不改变全局开关
augroup ALEFiletypePolicy
    autocmd!
    autocmd FileType * call s:ApplyALEForFiletype()
augroup END


" 设置格式化器
let g:ale_fixers = {
\   'sh': ['shfmt'],
\   'lua': ['stylua'],
\}
" 定制错误和告警标签
let g:ale_sign_error = '>>'
let g:ale_sign_warning = '--'
" 修改回显的格式
let g:ale_echo_msg_error_str = 'E'
let g:ale_echo_msg_warning_str = 'W'
let g:ale_echo_msg_format = '[%linter%] %s [%severity%]'
" 在airline中显示错误消息
let g:airline#extensions#ale#enabled = 1
" 让浮动窗口的边框更好看
let g:ale_floating_window_border = ['│', '─', '╭', '╮', '╯', '╰', '│', '─']
" 禁用ale的虚拟文本行
let g:ale_virtualtext_cursor = 0
" 保存的时候不要自动检查
let g:ale_lint_on_save = 0
" 不保存历史记录
let g:ale_history_enabled = 0

" --- StyLua  ---
let g:ale_lua_stylua_options = '--indent-type Spaces'
    \ . ' --indent-width 4'
    \ . ' --column-width 100'
    \ . ' --call-parentheses Always'
    \ . ' --quote-style AutoPreferDouble'
    \ . ' --preserve-block-newline-gaps Preserve'
    \ . ' --line-endings Unix'
    \ . ' --collapse-simple-statement Always'
    \ . ' --no-editorconfig'

" 这里的注释只是对上面的说明，VIM的跨行语句中不能写注释！
" let g:ale_lua_stylua_options = '--indent-type Spaces'
"     \ . ' --indent-width 4'
"     \ . ' --column-width 100'                     " 行宽
"     \ . ' --call-parentheses Always'              " 强制括号：这是对齐的基石
"     \ . ' --quote-style AutoPreferDouble'         " 双引号优先
"     \ . ' --preserve-block-newline-gaps Preserve' " 如果你手动在块前后留了空行，不许删
"     \ . ' --line-endings Unix'                    " 强制 Unix 换行符
"     \ . ' --collapse-simple-statement Always'     " 允许把 if ... then return end 挤在一行
"     \ . ' --no-editorconfig'                      " 屏蔽掉所有隐藏的配置文件干扰

" 手动格式化
nnoremap <F9> :ALEFix<CR>



" }

" ----------------------------------------------------------------------------

" 手动关闭当前 buffer 的 ALE
nnoremap <leader>af :ALEDisableBuffer<cr>| " lint: 关闭当前 buffer 的 ALE 语法检查
" 手动打开当前 buffer 的 ALE
nnoremap <leader>ao :ALEEnableBuffer<cr>| " lint: 打开当前 buffer 的 ALE 语法检查

" ----------------------------------------------------------------------------

" =====================File: lint.vim }======================= 语法检查 ================================================

