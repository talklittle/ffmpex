defmodule FFmpexTest do
  use ExUnit.Case
  doctest FFmpex

  @fixture Path.join(__DIR__, "fixtures/test-mpeg.mpg")
  @output_path Path.join(System.tmp_dir(), "ffmpex-test-fixture.avi")

  import FFmpex
  use FFmpex.Options

  setup do
    on_exit(fn ->
      File.rm(@output_path)
    end)
  end

  # ffmpeg -i input.avi -b:v 64k -bufsize 64k output.avi
  test "set bitrate runs successfully" do
    command =
      FFmpex.new_command()
      |> add_global_option(option_y())
      |> add_input_file(@fixture)
      |> add_output_file(@output_path)
      |> add_stream_specifier(stream_type: :video)
      |> add_stream_option(option_b("64k"))
      |> add_file_option(option_maxrate("128k"))
      |> add_file_option(option_bufsize("64k"))

    assert {:ok, _} = execute(command)
  end

  test "get error with invalid options" do
    command =
      FFmpex.new_command()
      |> add_global_option(option_maxrate(-100))

    assert {:error, {_, 1}} = execute(command)
  end

  test "raise if invalid option context" do
    assert_raise ArgumentError, fn ->
      FFmpex.new_command()
      |> add_global_option(option_f("mpegts"))
    end
  end

  test "manually specified option struct" do
    manual_option = %FFmpex.Option{name: "-strict", argument: "very"}

    command =
      FFmpex.new_command()
      |> add_global_option(option_y())
      |> add_global_option(manual_option)
      |> add_input_file(@fixture)
      |> add_output_file(@output_path)

    assert {:ok, _} = execute(command)
  end

  test "error if invalid manual option name" do
    manual_option = %FFmpex.Option{name: "-thisisabadoptionitshouldfail", argument: "lolololol"}

    command =
      FFmpex.new_command()
      |> add_global_option(manual_option)
      |> add_input_file(@fixture)
      |> add_output_file(@output_path)

    assert {:error, {_, exit_status}} = execute(command)
    assert exit_status == 1 || exit_status == 8
  end

  test "can prepare arguments" do
    command =
      FFmpex.new_command()
      |> add_global_option(option_y())
      |> add_input_file(@fixture)
      |> add_output_file(@output_path)
      |> add_stream_specifier(stream_type: :video)
      |> add_stream_option(option_b("64k"))
      |> add_file_option(option_maxrate("128k"))
      |> add_file_option(option_bufsize("64k"))

    assert {executable, args} = prepare(command)
    assert Enum.count(args) == 10
    assert executable =~ "ffmpeg"
  end

  test "option arguments containing spaces stay a single argument" do
    command =
      FFmpex.new_command()
      |> add_global_option(%FFmpex.Option{name: "-report", argument: "a b"})
      |> add_input_file(@fixture)
      |> add_output_file(@output_path)
      |> add_stream_specifier(stream_type: :video)
      |> add_stream_option(option_filter("drawtext=text='c d'"))
      |> add_file_option(option_metadata("title=e f"))

    assert {_, args} = prepare(command)

    assert args == [
             "-report",
             "a b",
             "-i",
             @fixture,
             "-metadata",
             "title=e f",
             "-filter:v",
             "drawtext=text='c d'",
             @output_path
           ]
  end

  test "option name given as an atom" do
    command =
      FFmpex.new_command()
      |> add_global_option(%FFmpex.Option{name: :"-y"})
      |> add_input_file(@fixture)
      |> add_output_file(@output_path)
      |> add_stream_specifier(stream_type: :video)
      |> add_stream_option(%FFmpex.Option{name: :"-b", argument: "64k"})

    assert {_, ["-y", "-i", @fixture, "-b:v", "64k", @output_path]} = prepare(command)
  end

  test "raise if an option has no name" do
    command =
      FFmpex.new_command()
      |> add_global_option(%FFmpex.Option{argument: "-nostdin"})
      |> add_input_file(@fixture)
      |> add_output_file(@output_path)

    assert_raise ArgumentError, ~r/option has no name/, fn -> prepare(command) end
    assert_raise ArgumentError, ~r/option has no name/, fn -> execute(command) end
  end

  describe "an output path that starts with a dash" do
    setup do
      command =
        FFmpex.new_command()
        |> add_input_file(@fixture)
        |> add_output_file("-out.avi")
        |> add_file_option(option_t(1))

      {:ok, command: command}
    end

    test "is prepared as a file, not an option", %{command: command} do
      assert {_, ["-i", @fixture, "-t", "1", "./-out.avi"]} = prepare(command)
    end

    test "is written by ffmpeg", %{command: command} do
      dir = Path.join(System.tmp_dir!(), "ffmpex-test-#{System.unique_integer([:positive])}")
      File.mkdir_p!(dir)
      on_exit(fn -> File.rm_rf!(dir) end)

      File.cd!(dir, fn ->
        assert {:ok, _} = execute(command)
        assert File.exists?("-out.avi")
      end)
    end

    test "is written by ffmpeg when it is only two dashes" do
      dir = Path.join(System.tmp_dir!(), "ffmpex-test-#{System.unique_integer([:positive])}")
      File.mkdir_p!(dir)
      on_exit(fn -> File.rm_rf!(dir) end)

      command =
        FFmpex.new_command()
        |> add_input_file(@fixture)
        |> add_output_file("--")
        |> add_file_option(option_t(1))
        |> add_file_option(option_f("avi"))

      assert {_, ["-i", @fixture, "-f", "avi", "-t", "1", "./--"]} = prepare(command)

      File.cd!(dir, fn ->
        assert {:ok, _} = execute(command)
        assert File.exists?("--")
      end)
    end
  end

  describe "a file path that is not a binary" do
    test "raises for a list on an input file" do
      command =
        FFmpex.new_command()
        |> add_input_file(%FFmpex.File{path: [@fixture, "-y", "-report"]})
        |> add_output_file(@output_path)

      assert_raise ArgumentError, ~r/file path is not a binary/, fn -> prepare(command) end
      assert_raise ArgumentError, ~r/file path is not a binary/, fn -> execute(command) end
    end

    test "raises for a list on an output file" do
      command =
        FFmpex.new_command()
        |> add_input_file(@fixture)
        |> add_output_file(%FFmpex.File{path: ["-report", @output_path]})

      assert_raise ArgumentError, ~r/file path is not a binary/, fn -> prepare(command) end
      assert_raise ArgumentError, ~r/file path is not a binary/, fn -> execute(command) end
    end

    test "raises for a file with no path" do
      command =
        FFmpex.new_command()
        |> add_input_file(@fixture)
        |> add_output_file(%FFmpex.File{})

      assert_raise ArgumentError, ~r/file path is not a binary/, fn -> prepare(command) end
      assert_raise ArgumentError, ~r/file path is not a binary/, fn -> execute(command) end
    end
  end

  test "update option writes an image to the exact output path" do
    dir = Path.join(System.tmp_dir!(), "ffmpex-test-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)

    command =
      FFmpex.new_command()
      |> add_input_file(@fixture)
      |> add_output_file(Path.join(dir, "frame-%d.png"))
      |> add_file_option(option_vframes(1))
      |> add_file_option(option_update(1))

    assert {:ok, _} = execute(command)
    assert File.ls!(dir) == ["frame-%d.png"]
  end

  test "update option is not valid for an input file" do
    command =
      FFmpex.new_command()
      |> add_input_file(@fixture)

    assert_raise ArgumentError, ~r/-update is not valid in the :input context/, fn ->
      add_file_option(command, option_update(1))
    end
  end

  test "stdout as the output is prepared as a lone dash" do
    command =
      FFmpex.new_command()
      |> add_input_file(@fixture)
      |> to_stdout()
      |> add_file_option(option_f("avi"))

    assert {_, ["-i", @fixture, "-f", "avi", "-"]} = prepare(command)
  end

  test "no option is defined by more than one module imported by FFmpex.Options" do
    duplicates =
      for {module, functions} <- __ENV__.functions, function <- functions do
        {function, module}
      end
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
      |> Enum.filter(fn {_function, modules} -> length(modules) > 1 end)

    assert duplicates == []
  end

  test "can get output from stdout" do
    command =
      FFmpex.new_command()
      |> add_input_file(@fixture)
      |> to_stdout()
      |> add_file_option(option_f("avi"))

    assert {:ok, stdout_binary} = execute(command)
    assert is_binary(stdout_binary)
  end
end
