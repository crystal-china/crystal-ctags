require "./spec_helper"

private def with_ctags_sources(contents : Array(String), &)
  filenames = [] of String
  contents.each do |content|
    file = File.tempfile("crystal-ctags-spec", ".cr")
    filenames << file.path
    file.print(content)
    file.close
  end
  yield filenames
ensure
  filenames.try &.each { |filename| File.delete(filename) }
end

describe CrystalCtags::Ctags do
  it "skips the entire invalid file and keeps tags from files before and after it" do
    with_ctags_sources([
      "class BeforeSyntaxError\nend\n",
      "class MustNotBeIndexed\nend\nvalues = {\"first\" => \"value\", \"key\": \"value\"}\n",
      "class AfterSyntaxError\nend\n",
    ]) do |filenames|
      names = CrystalCtags::Ctags.new(filenames).tags.map(&.name)
      names.should eq(["BeforeSyntaxError", "AfterSyntaxError"])
    end
  end

  it "still generates a tags file when all input files have syntax errors" do
    with_ctags_sources(["module MissingEnd\n"]) do |filenames|
      tags = CrystalCtags::Ctags.new(filenames)
      tags.tags.should be_empty
      tags.to_s.should contain("!_TAG_FILE_FORMAT\t2\t")
    end
  end

  it "does not silently skip file read errors" do
    expect_raises(File::NotFoundError) do
      CrystalCtags::Ctags.new([File.tempname("crystal-ctags-missing", ".cr")])
    end
  end
end
