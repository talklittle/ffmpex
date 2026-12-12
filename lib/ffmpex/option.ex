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

  @doc false
  @spec command_arguments(t, name_suffix :: binary) :: [binary]
  def command_arguments(option, name_suffix \\ "")

  def command_arguments(%__MODULE__{name: nil} = option, _name_suffix) do
    raise ArgumentError, "option has no name: #{inspect(option)}"
  end

  def command_arguments(%__MODULE__{name: name, require_arg: false, argument: nil}, name_suffix) do
    [to_string(name) <> name_suffix]
  end

  def command_arguments(%__MODULE__{name: name, argument: arg}, name_suffix) when not is_nil(arg) do
    [to_string(name) <> name_suffix, to_string(arg)]
  end
end
