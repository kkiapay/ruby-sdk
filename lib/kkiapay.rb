require "net/http"
require "json"
require "uri"

class Kkiapay
    BASE_URL = "https://api.kkiapay.me"
    SANDBOX_URL = "https://api-sandbox.kkiapay.me"

    # Raised when the API cannot be reached: the outcome of the call is unknown.
    class Error < StandardError; end

    def initialize(public_key, private_key, secret, sandbox=false)
        @headers =  {
            "Accept" => "application/json",
            "Content-Type" => "application/json",
            "X-SECRET-KEY" => secret,
            "X-API-KEY"=> public_key,
            "X-PRIVATE-KEY"=> private_key,
        }

        @url = sandbox ? SANDBOX_URL : BASE_URL
    end

    # Returns the JSON body sent by the API, as a string.
    # Before delivering, check status == "SUCCESS", the amount, that the transaction
    # belongs to your order, and that it has not already been used.
    def verify_transaction(transaction_id)
        post("/api/v1/transactions/status", { "transactionId" => transaction_id })
    end

    def refund_transaction(transaction_id)
        post("/api/v1/transactions/revert", { "transactionId" => transaction_id })
    end

    def setup_payout(options)
        post("/merchant/payouts/schedule", options)
    end

    private

    def post(path, body)
        uri = URI.parse(@url + path)
        https = Net::HTTP.new(uri.host, uri.port)
        https.use_ssl = true
        https.open_timeout = 10
        https.read_timeout = 30
        https.max_retries = 0
        req = Net::HTTP::Post.new(uri.path, @headers)
        req.body = body.to_json
        https.request(req).body
    rescue SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError => e
        raise Error, "kkiapay API unreachable: #{e.message}"
    end
end
