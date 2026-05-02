defmodule FFmpex.Command do
  @moduledoc """
  This module is generally meant to be used as an opaque "builder" object.
  It's not intended to be used or referenced outside of the FFmpex library internals.

  Use `FFmpex.new_command/0` to instantiate this module.
  See `FFmpex` module documentation for the API.
  """

  alias FFmpex.File
  alias FFmpex.Option

  @type files          :: [File.t]
  @type global_options :: [Option.t]

  @type t :: %__MODULE__{
    files:          files,
    global_options: global_options
  }

  defstruct files:          [],
            global_options: []

end
