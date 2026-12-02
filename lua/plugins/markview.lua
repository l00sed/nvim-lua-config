local headings = {
  enable = true,
  shift_width = 0,
  heading_1 = {
    style = "label",
    padding_left = " 󰉫 ─ ",
    padding_left_hl = "MarkviewHeading1",
    padding_right = "  ",
    padding_right_hl = "MarkviewHeading1",
    icon = "",
    sign = ""
  },
  heading_2 = {
    style = "label",
    padding_left = " 󰉬 ─ ",
    padding_left_hl = "MarkviewHeading2",
    padding_right = "  ",
    padding_right_hl = "MarkviewHeading2",
    icon = "",
    sign = ""
  },
  heading_3 = {
    style = "label",
    padding_left = " 󰉭 ─ ",
    padding_left_hl = "MarkviewHeading3",
    padding_right = "  ",
    padding_right_hl = "MarkviewHeading3",
    icon = "",
    sign = ""
  },
  heading_4 = {
    style = "label",
    padding_left = " 󰉮 ─ ",
    padding_left_hl = "MarkviewHeading4",
    padding_right = "  ",
    padding_right_hl = "MarkviewHeading4",
    icon = "",
    sign = ""
  },
  heading_5 = {
    style = "label",
    padding_left = " 󰉯 ─ ",
    padding_left_hl = "MarkviewHeading5",
    padding_right = "  ",
    padding_right_hl = "MarkviewHeading5",
    icon = "",
    sign = ""
  },
  heading_6 = {
    style = "label",
    padding_left = " 󰉰 ─ ",
    padding_left_hl = "MarkviewHeading6",
    padding_right = "  ",
    padding_right_hl = "MarkviewHeading6",
    icon = "",
    sign = ""
  }
}

local horizontal_rules = {
  enable = true,
  parts = {
    {
      type = "repeating",
      --- Amount of time to repeat the text
      --- Can be an integer or a function.
      --- If the value is a function the "buffer" ID
      --- is provided as the parameter.
      ---@type integer | fun(buffer: integer): nil
      repeat_amount = function (_buffer)
        local textoff = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].textoff;
        return math.floor((vim.o.columns - textoff - 3) / 2);
      end,
      --- Text to repeat.
      ---@type string
      text = "─",
      --- Highlight group for this part.
      --- Can be a string(for solid color) or a
      --- list of string(for gradient)
      ---@type string[] | string
      hl = {
        "IndentBlanklineIndent1",
        "IndentBlanklineIndent3",
        "IndentBlanklineIndent5",
        "IndentBlanklineIndent7",
        "IndentBlanklineIndent9",
        "IndentBlanklineIndent11",
        "IndentBlanklineIndent13",
        "IndentBlanklineIndent15",
        "IndentBlanklineIndent17",
        "IndentBlanklineIndent20"
      },
      --- Placement direction of the gradient.
      ---@type "left" | "right"
      direction = "left"
    },
    {
      type = "text",
      text = "─",
      ---@type string?
      hl = "IndentBlanklineIndent23"
    },
    {
      type = "repeating",
      --- Amount of time to repeat the text
      --- Can be an integer or a function.
      --- If the value is a function the "buffer" ID
      --- is provided as the parameter.
      ---@type integer | fun(buffer: integer): nil
      repeat_amount = function (_buffer)
        local textoff = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].textoff;
        return math.floor((vim.o.columns - textoff - 3) / 2);
      end,
      --- Text to repeat.
      ---@type string
      text = "─",
      --- Highlight group for this part.
      --- Can be a string(for solid color) or a
      --- list of string(for gradient)
      ---@type string[] | string
      hl = {
        "IndentBlanklineIndent1",
        "IndentBlanklineIndent3",
        "IndentBlanklineIndent5",
        "IndentBlanklineIndent7",
        "IndentBlanklineIndent9",
        "IndentBlanklineIndent11",
        "IndentBlanklineIndent13",
        "IndentBlanklineIndent15",
        "IndentBlanklineIndent17",
        "IndentBlanklineIndent20"
      },
      --- Placement direction of the gradient.
      ---@type "left" | "right"
      direction = "right"
    }
  }
}

local function render_math_subscript(namespace, buffer, item)
  local renderer = require("markview.renderers.latex")

  if item.preview then
    renderer.subscript(buffer, item)
    return
  end

  local range = item.range
  local opening_width = item.parenthesis and 2 or 1

  vim.api.nvim_buf_set_extmark(buffer, namespace, range.row_start, range.col_start, {
    end_col = range.col_start + opening_width,
    conceal = "",
    virt_text_pos = "inline",
    virt_text = { { "[", "MarkviewMathSubscript" } },
    hl_mode = "combine"
  })

  if item.parenthesis then
    vim.api.nvim_buf_set_extmark(buffer, namespace, range.row_end, range.col_end - 1, {
      end_col = range.col_end,
      conceal = "",
      virt_text_pos = "inline",
      virt_text = { { "]", "MarkviewMathSubscript" } },
      hl_mode = "combine"
    })
  end

  vim.api.nvim_buf_set_extmark(buffer, namespace, range.row_start, range.col_start, {
    end_row = range.row_end,
    end_col = range.col_end,
    hl_group = "MarkviewMathSubscript"
  })
end

--- Builds an extmark that hides a `{` or `}` brace and shows `text` in its place.
local function frac_brace(text, col_key)
  return function(item)
    return {
      end_col = col_key == "start" and item.range[2] + 1 or item.range[4],
      conceal = "",
      virt_text_pos = "inline",
      virt_text = { { text, text == "/" and "@keyword.function" or "@punctuation.bracket" } },
      hl_mode = "combine"
    }
  end
end

local function brace_end_offset(range)
  return { range[1], range[2], range[3], range[4] - 1 }
end

-- Render \frac{a}{b} as (a/b) so each fraction reads as a single unit,
-- instead of the default (a) ÷ (b), which looks like a chain of operations.
local frac = {
  condition = function(item)
    return #item.args == 2
  end,
  on_command = { conceal = "" },
  on_args = {
    {
      on_before = frac_brace("(", "start"),
      after_offset = brace_end_offset,
      on_after = frac_brace("/", "end")
    },
    {
      on_before = frac_brace("", "start"),
      after_offset = brace_end_offset,
      on_after = frac_brace(")", "end")
    }
  }
}

local opts = {
  experimental = {
    check_rtp_message = false,
  },
  preview = {
    -- Initial plugin state,
    -- true = show preview
    -- false = don't show preview
    enable = true,
    -- Buffer types to ignored
    ignore_buftypes = {},
    -- Delay, in miliseconds
    -- to wait before a redraw occurs(after an event is triggered)
    debounce = 250,
    -- Filetypes where the plugin is enabled
    filetypes = {
      "markdown",
      "quarto",
      "rmd",
      "mdx",
      "latex",
      "codecompanion",
      "copilot-chat",
      "opencode_output"
    },
    -- Max file size that is rendered entirely
    max_buf_lines = 100000,
    -- Modes where preview is shown
    modes = { "n", "no", "c" },
    -- Lines from the cursor to draw when the
    -- file is too big
    draw_range = 100,
  },
  markdown = {
    enable = true,
    block_quotes = {},
    code_blocks = {
      enable = true,
      border_hl = "MarkviewCode",
      info_hl = "MarkviewCodeInfo",
      label_hl = "MarkviewCodeInfo",
      label_direction = "right",
      min_width = 40,
      pad_amount = 2,
      pad_char = " ",
      sign = false,
      sign_hl = nil,
      style = "block",
      language_names = nil
    },
    headings = headings,
    horizontal_rules = horizontal_rules,
    list_items = {},
    tables = {},
    metadata_plus = {},
    metadata_minus = {},
    reference_definitions = {}
  },
  markdown_inline = {},
  latex = {
    commands = {
      frac = frac,
      lim = {
        on_command = {
          conceal = "",
          virt_text_pos = "inline",
          virt_text = { { "lim", "MarkviewMathOperator" } },
          hl_mode = "combine"
        }
      }
    },
    fonts = {
      default = {
        enable = true,
        hl = "MarkviewMath"
      }
    },
    subscripts = {
      hl = "MarkviewMathSubscript"
    },
    superscripts = {
      hl = "MarkviewMathSuperscript"
    },
    symbols = {
      hl = "MarkviewMathSymbol"
    }
  },
  renderers = {
    latex_subscript = render_math_subscript
  },
  -- Highlight groups to use
  -- "dynamic" | "light" | "dark"
  highlight_groups = "dynamic",
  -- Modes where hybrid mode is enabled
  hybrid_modes = nil,
}

require("markview").setup(opts)

vim.api.nvim_create_autocmd("User", {
	pattern = "MarkviewAttach",
  callback = function ()
    vim.opt_local.number = false
  end
})
