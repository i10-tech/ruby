# frozen_string_literal: true

require "base64"
require "openssl"

RSpec.describe "README examples" do
  let(:readme_path) { File.expand_path("../README.md", __dir__) }
  let(:readme_text) { File.read(readme_path) }

  it "compiles every Ruby code block in README.md" do
    blocks = readme_text.scan(/```(?:ruby|rb)\n(.*?)```/m).flatten
    expect(blocks).not_to be_empty

    blocks.each do |code|
      expect { RubyVM::InstructionSequence.compile(code) }.not_to raise_error
    end
  end

  it "executes the README usage examples against a stubbed HTTP layer" do
    blocks = readme_text.scan(/```(?:ruby|rb)\n(.*?)```/m).flatten
    runnable = blocks.select { |code| code.include?("I10::Emails.send") || code.include?("I10::Batch.send") || code.include?("I10::Webhooks.verify") }
    expect(runnable.length).to eq(3)

    secret = "i10_whsec_#{Base64.strict_encode64("readme-example-secret-32-bytes!!")}"
    raw_body = '{"type":"email.sent","data":{"email_id":"em_1"}}'
    timestamp = Time.now.to_i.to_s
    msg_id = "msg_readme_1"
    sig_bytes = OpenSSL::HMAC.digest(
      "sha256",
      Base64.strict_decode64(secret.sub("i10_whsec_", "")),
      "#{msg_id}.#{timestamp}.#{raw_body}"
    )
    request_headers = {
      "webhook-id" => msg_id,
      "webhook-timestamp" => timestamp,
      "webhook-signature" => "v1,#{Base64.strict_encode64(sig_bytes)}"
    }

    fake_resp = double("HTTParty::Response",
                       body: '{"id":"em_1","data":[{"id":"em_1"},{"id":"em_2"}]}',
                       parsed_response: { "id" => "em_1", "data" => [{ "id" => "em_1" }, { "id" => "em_2" }] },
                       headers: { "content-type" => "application/json" })
    allow(HTTParty).to receive(:send).and_return(fake_resp)

    prev_key = ENV["I10_API_KEY"]
    prev_secret = ENV["I10_WEBHOOK_SECRET"]
    ENV["I10_API_KEY"] = "i10_live_readme_test"
    ENV["I10_WEBHOOK_SECRET"] = secret

    begin
      runnable.each do |code|
        sandbox = Object.new
        sandbox.define_singleton_method(:puts) { |*| nil }
        sandbox.define_singleton_method(:raw_body) { raw_body }
        sandbox.define_singleton_method(:request_headers) { request_headers }
        sandbox.instance_eval(code, readme_path)
      end

      error_block = blocks.find { |code| code.include?("rescue I10::Error::NotFoundError") }
      expect(error_block).not_to be_nil

      not_found_body = '{"statusCode":404,"name":"not_found","message":"Email not found"}'
      not_found_resp = double("HTTParty::Response",
                              body: not_found_body,
                              parsed_response: JSON.parse(not_found_body),
                              headers: { "content-type" => "application/json" })
      allow(HTTParty).to receive(:send).and_return(not_found_resp)

      warnings = []
      error_sandbox = Object.new
      error_sandbox.define_singleton_method(:warn) { |msg| warnings << msg }
      error_sandbox.instance_eval(error_block, readme_path)
      expect(warnings.first).to include("Not found (404 not_found): Email not found")
    ensure
      ENV["I10_API_KEY"] = prev_key
      ENV["I10_WEBHOOK_SECRET"] = prev_secret
    end
  end
end
