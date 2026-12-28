require "minitest/autorun"
require "yaml"

class CiWorkflowTest < Minitest::Test
  WORKFLOW_PATH = File.expand_path("../.github/workflows/blank.yml", __dir__)

  def setup
    @workflow = YAML.load_file(WORKFLOW_PATH)
  end

  def test_push_and_pull_request_triggers_are_limited_to_main
    triggers = workflow_triggers

    assert_equal ["main"], triggers.fetch("push").fetch("branches")
    assert_equal ["main"], triggers.fetch("pull_request").fetch("branches")
  end

  def test_workflow_can_be_started_manually
    assert workflow_triggers.key?("workflow_dispatch")
  end

  def test_build_job_runs_this_test_suite
    build = @workflow.fetch("jobs").fetch("build")
    test_step = build.fetch("steps").find do |step|
      step["run"] == "ruby -Itest test/ci_workflow_test.rb"
    end

    refute_nil test_step
  end

  private

  def workflow_triggers
    @workflow.fetch("on") { @workflow.fetch(true) }
  end
end
