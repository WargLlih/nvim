local terminals = {}

local function closeAllWindows()
  for n = 0, 9 do
    local term = terminals[n]

    if not term then
      goto continue
    end

    if vim.api.nvim_win_is_valid(term.win) then
      vim.api.nvim_win_hide(term.win)
      print("Terminal %d hiden", n)
    end

    ::continue::
  end
end



local function createWindow(name, buf)
  closeAllWindows()

  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.8)
  local col = math.floor((vim.o.columns - width) / 2)
  local row = math.floor((vim.o.lines - height) / 2)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = col,
    row = row,
    border = 'rounded',
    title = name,
    title_pos = 'center',
  })

  vim.cmd('startinsert')

  print("  > Window created!")
  return win
end

local function createTerminal(index)
  local name = string.format("Terminal %d", index)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = createWindow(name, buf)
  return { name = name, buf = buf, win = win }
end


local function toggle_terminal(n)
  local term = terminals[n]

  if term then
    print("Term exists", tostring(term))
    -- if it is valid, hide it (keep process running)
    if vim.api.nvim_win_is_valid(term.win) then
      vim.api.nvim_win_hide(term.win)
      print(" > Terminal hiden")
    else
      -- valid = false -> it is hiden, so create a new window, but keep the buf
      local win = createWindow(term.name, term.buf)
      term.win = win
      print(" > Terminal re-opened")
    end

    return
  end

  term = createTerminal(n)
  terminals[n] = term

  vim.fn.jobstart(vim.o.shell, {
    term = true,
    on_exit = function()
      term = terminals[n]

      if not term then
        print("term=", tostring(term))
        return
      end

      if vim.api.nvim_win_is_valid(term.win) then
        vim.api.nvim_win_close(term.win, true)
      end

      if vim.api.nvim_buf_is_valid(term.buf) then
        vim.api.nvim_buf_delete(term.buf, { force = true })
      end

      terminals[n] = nil
      print("Terminal %d destryed", 3)
    end
  })
end


--

for n = 0, 9 do
  vim.keymap.set({ "n", "t" }, "<A-" .. n .. ">", function()
    toggle_terminal(n)
  end, { desc = "Terminal " .. n })
end
