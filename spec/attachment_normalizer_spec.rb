# frozen_string_literal: true

require "base64"
require "json"

RSpec.describe I10::AttachmentNormalizer do
  before do
    I10.api_key = "i10_live_123"
  end

  let(:raw_bytes) { "Hello world! " * 10 }
  let(:strict_b64) { Base64.strict_encode64(raw_bytes) }
  let(:wrapped_b64) { Base64.encode64(raw_bytes) }

  def stub_post_json(response_hash)
    captured = nil
    resp = double("HTTParty::Response",
                  body: response_hash.to_json,
                  parsed_response: response_hash,
                  headers: { "content-type" => "application/json" })
    allow(HTTParty).to receive(:send) do |_verb, _url, options|
      captured = JSON.parse(options[:body])
      resp
    end
    -> { captured }
  end

  it "converts byte arrays to strict base64 in Emails.send without mutating input" do
    original = {
      from: "a@example.com",
      to: ["b@example.com"],
      subject: "s",
      text: "t",
      attachments: [{ filename: "hello.txt", content: raw_bytes.bytes }]
    }
    captured = stub_post_json("id" => "em_1")

    I10::Emails.send(original)

    expect(captured.call["attachments"].first["content"]).to eq(strict_b64)
    expect(original[:attachments].first[:content]).to be_a(Array)
  end

  it "strips newlines from Base64.encode64 content" do
    expect(wrapped_b64).to include("\n")
    normalized = described_class.normalize_email(
      "attachments" => [{ "filename" => "hello.txt", "content" => wrapped_b64 }]
    )
    expect(normalized["attachments"].first["content"]).to eq(strict_b64)
  end

  it "leaves URL path attachments untouched so the API handles them" do
    params = {
      attachments: [{ filename: "invoice.pdf", path: "https://example.com/invoice.pdf" }]
    }
    normalized = described_class.normalize_email(params)
    expect(normalized[:attachments].first[:path]).to eq("https://example.com/invoice.pdf")
    expect(normalized[:attachments].first).not_to have_key(:content)
  end

  it "normalizes attachments inside Batch.send" do
    emails = [
      {
        from: "a@example.com",
        to: ["b@example.com"],
        subject: "s",
        text: "t",
        attachments: [{ filename: "hello.txt", content: raw_bytes.bytes }]
      }
    ]
    captured = stub_post_json("data" => [{ "id" => "em_1" }])

    I10::Batch.send(emails)
    expect(captured.call.first["attachments"].first["content"]).to eq(strict_b64)
  end
end
