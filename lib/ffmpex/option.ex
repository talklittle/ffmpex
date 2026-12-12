defmodule FFmpex.Option do
  @moduledoc """
  An ffmpeg command line option.

  The `option_*` functions in the `FFmpex.Options` modules return these structs.
  For an option FFmpex does not define, build one directly:

      %FFmpex.Option{name: "-strict", argument: "very"}

  `:contexts` lists where the option may be used: `:global`, `:input`, `:output`, `:per_stream`.
  `FFmpex.add_global_option/2`, `FFmpex.add_file_option/2` and `FFmpex.add_stream_option/2`
  raise `ArgumentError` when the option does not allow that place.
  The default, `:unspecified`, skips the check.
  """

  @type name :: binary
  @type argument :: String.Chars.t() | nil
  @type require_arg :: boolean
  @type contexts :: :unspecified | [context]
  @type context :: :input | :output | :global | :per_stream | :per_metadata

  @type t :: %__MODULE__{
          name: name,
          argument: argument,
          require_arg: require_arg,
          contexts: contexts
        }

  defstruct name: nil,
            argument: nil,
            require_arg: false,
            contexts: :unspecified
end
