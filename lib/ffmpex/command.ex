defmodule FFmpex.Command do
  @moduledoc """
  An ffmpeg command: its global options and its input and output files.

  The builder functions in `FFmpex` are the primary API for building commands.
  Start with `FFmpex.new_command/0` and add files and options from there.

  For advanced customization, the struct can also be modified directly,
  for example to change or remove a file or option that was already added.
  `:files` and `:global_options` hold the most recently added entry first.
  """

  alias FFmpex.File
  alias FFmpex.Option

  @type files :: [File.t()]
  @type global_options :: [Option.t()]

  @type t :: %__MODULE__{
          files: files,
          global_options: global_options
        }

  defstruct files: [],
            global_options: []
end
