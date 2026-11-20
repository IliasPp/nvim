require "nvchad.autocmds"

-- New .tex files: insert a template from ~/Projects/.templates/
-- One template -> inserted directly; several -> pick one; none -> left empty.
local tex_template_dir = vim.fn.expand "~/Projects/.templates"

vim.api.nvim_create_autocmd("BufNewFile", {
  pattern = "*.tex",
  group = vim.api.nvim_create_augroup("TexTemplate", { clear = true }),
  desc = "Insert LaTeX template into new .tex files",
  callback = function(args)
    local buf = args.buf
    local templates = vim.fn.globpath(tex_template_dir, "*.tex", false, true)
    if #templates == 0 then
      vim.notify("No .tex templates in " .. tex_template_dir, vim.log.levels.WARN)
      return
    end

    local function insert(path)
      if not path or not vim.api.nvim_buf_is_valid(buf) then return end
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.fn.readfile(path))
      vim.bo[buf].modified = true
      -- jump to a %CURSOR% marker if the template has one
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      for i, line in ipairs(lines) do
        local col = line:find("%CURSOR%", 1, true)
        if col then
          lines[i] = line:gsub("%%CURSOR%%", "", 1)
          vim.api.nvim_buf_set_lines(buf, i - 1, i, false, { lines[i] })
          pcall(vim.api.nvim_win_set_cursor, 0, { i, col - 1 })
          break
        end
      end
    end

    if #templates == 1 then
      insert(templates[1])
    else
      vim.schedule(function()
        vim.ui.select(templates, {
          prompt = "LaTeX template:",
          format_item = function(p) return vim.fn.fnamemodify(p, ":t") end,
        }, insert)
      end)
    end
  end,
})
