# Run with: ruby tests/test.rb
require "minitest/autorun"
require_relative "../lib/kkiapay"

class KkiapayTest < Minitest::Test
  Response = Struct.new(:body)

  def setup
    calls = @calls = []
    result = @result = [nil]
    Net::HTTP.class_eval do
      define_method(:request) do |req, *_|
        calls << [address, req]
        raise result[0] if result[0].is_a?(Exception)
        Response.new('{"status":"SUCCESS"}')
      end
    end
  end

  def test_verify
    body = Kkiapay.new("pub", "pri", "sec", true).verify_transaction("T1")
    assert_equal "SUCCESS", JSON.parse(body)["status"]
    host, req = @calls.last
    assert_equal "api-sandbox.kkiapay.me", host
    assert_equal({ "transactionId" => "T1" }, JSON.parse(req.body))
    assert_equal "pri", req["X-PRIVATE-KEY"]
  end

  def test_payout_sends_its_options
    Kkiapay.new("pub", "pri", "sec").setup_payout({ "algorithm" => "roof" })
    assert_equal({ "algorithm" => "roof" }, JSON.parse(@calls.last[1].body))
  end

  def test_network_failure
    @result[0] = Errno::ECONNREFUSED.new
    assert_raises(Kkiapay::Error) { Kkiapay.new("pub", "pri", "sec").verify_transaction("T1") }
  end
end
