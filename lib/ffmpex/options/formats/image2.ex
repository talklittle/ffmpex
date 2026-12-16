defmodule FFmpex.Options.Formats.Image2 do
  @moduledoc """
  * https://www.ffmpeg.org/ffmpeg-formats.html#image2-1
  * https://www.ffmpeg.org/ffmpeg-formats.html#image2_002c-image2pipe
  """

  alias FFmpex.Option

  @known_options %{
    pattern_type: %Option{name: "-pattern_type", require_arg: true, contexts: [:input]},
    update:       %Option{name: "-update", require_arg: true, contexts: [:output]},
  }

  require FFmpex.Options.Helpers
  FFmpex.Options.Helpers.option_functions(@known_options)

end
