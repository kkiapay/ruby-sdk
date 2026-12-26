# KKIAPAY RUBY-SDK

## Installing

Using RubyGems:

```bash
    $ gem install kkiapay
```

## Initialization

```rb

require "kkiapay"

sandbox = false
# setup your api key (https://www.kkiapay.me)
k = Kkiapay.new('your_public_key', 'your_private_key', 'your_secret_key', sandbox)
```

## Request to retrieve transactions

#### EXAMPLE

```rb
# Request to retrieve transactions
result = k.verify_transaction('transaction_id')
puts result
```

## Request to revert transaction

#### EXAMPLE

```rb
# Request to retrieve transactions
result = k.refund_transaction('transaction_id')
puts result
```


## Before you deliver an order

Always verify the transaction from your server, never from the browser or the app, and check that:

1. `status` is `SUCCESS`;
2. `amount` covers the amount of the order;
3. `state` (the `data` given to the widget) refers to this very order;
4. the `transactionId` has never been used for another order.

If the API cannot be reached, the outcome is unknown: keep the order pending and try again later.
