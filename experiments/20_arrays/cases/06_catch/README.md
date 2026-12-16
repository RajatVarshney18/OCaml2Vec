# 06 catch

A failed bounds check enters a local handler. A failed store must leave the first slot unchanged.

Compare [source](example.ml), [inferred signature](dumps/typedtree/inferred.txt), [Cmm and SSA](WALKTHROUGH.md) and [results](dumps/validation/results.txt). See [shared rules and limits](../../README.md).
