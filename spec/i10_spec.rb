# frozen_string_literal: true

RSpec.describe I10 do
  it "has version 0.1.0" do
    expect(I10::VERSION).to eq("0.1.0")
  end

  it "uses https://api.i10.tech/ as the default base URL" do
    expect(I10::Request::BASE_URL).to eq("https://api.i10.tech/")
  end

  it "defaults api_key to ENV['I10_API_KEY'] when not explicitly assigned" do
    prev_env = ENV["I10_API_KEY"]
    had_ivar = I10.instance_variable_defined?(:@api_key)
    prev_ivar = had_ivar ? I10.instance_variable_get(:@api_key) : nil

    begin
      I10.remove_instance_variable(:@api_key) if I10.instance_variable_defined?(:@api_key)
      ENV["I10_API_KEY"] = "i10_live_from_env"
      expect(I10.api_key).to eq("i10_live_from_env")

      I10.api_key = nil
      expect(I10.api_key).to be_nil
    ensure
      ENV["I10_API_KEY"] = prev_env
      if had_ivar
        I10.instance_variable_set(:@api_key, prev_ivar)
      elsif I10.instance_variable_defined?(:@api_key)
        I10.remove_instance_variable(:@api_key)
      end
    end
  end
end
