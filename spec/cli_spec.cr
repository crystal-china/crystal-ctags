require "./spec_helper"

describe "crystal-ctags CLI" do
  it "rejects directory inputs with a project-mode hint instead of a stack trace" do
    output_path = File.tempname("crystal-ctags-spec", ".tags")

    [["."], ["--output", output_path, "."]].each do |args|
      output = IO::Memory.new
      error = IO::Memory.new
      status = Process.run(
        "crystal",
        ["run", "src/cli.cr", "--"] + args,
        chdir: File.expand_path("..", __DIR__),
        output: output,
        error: error
      )

      status.exit_code.should eq(2)
      output.to_s.should be_empty
      error.to_s.should contain("Use crystal-ctags --project.")
      error.to_s.should_not contain("Unhandled exception")
      File.exists?(output_path).should be_false
    end
  end
end
