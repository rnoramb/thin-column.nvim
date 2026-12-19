local M = {}

local ns = vim.api.nvim_create_namespace('thin-column')

local function draw(buf)
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  local tw = vim.bo[buf].textwidth

  if tw == 0 or vim.bo[buf].buftype ~= '' then
    return
  end

  local win = vim.fn.bufwinid(buf)

  if win == -1 then
    return
  end

  local first = vim.api.nvim_win_call(win, function()
    return vim.fn.line('w0') - 1
  end)

  local last = vim.api.nvim_win_call(win, function()
    return vim.fn.line('w$')
  end)

  local lines = vim.api.nvim_buf_get_lines(buf, first, last, false)

  for i, line in ipairs(lines) do
    if vim.fn.strdisplaywidth(line) <= tw then
      vim.api.nvim_buf_set_extmark(buf, ns, first + i - 1, 0, {
        virt_text = { { '│', 'NonText' } },
        virt_text_win_col = tw,
        hl_mode = 'combine',
      })
    end
  end
end

local group = vim.api.nvim_create_augroup('ThinColumn', { clear = true })

function M.setup()
  vim.api.nvim_create_autocmd({
    'BufWinEnter',
    'TextChanged',
    'TextChangedI',
    'WinScrolled',
    'VimResized',
  }, {
    group = group,
    callback = function(ev)
      draw(ev.buf)
    end,
  })

  vim.api.nvim_create_autocmd('OptionSet', {
    group = group,
    pattern = 'textwidth',
    callback = function()
      draw(vim.api.nvim_get_current_buf())
    end,
  })

  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    callback = function(ev)
      draw(ev.buf)
    end,
  })

  vim.api.nvim_create_user_command('ThinColumnRefresh', function()
    draw(vim.api.nvim_get_current_buf())
  end, {
    desc = 'Actualizar línea Thin Column',
  })
end

return M
