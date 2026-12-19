//// Example: use Mocktail to test a validator that reads an inline datum from
//// a transaction reference input.
////
//// The example validator [`reference_datum_example`] only allows a spending
//// transaction when one of its reference inputs carries a specific inline
//// datum. The three tests below cover the outcomes built with Mocktail's
//// `ref_tx_in` and `ref_tx_in_inline_datum` helpers:
////
//// 1. `accept_expected_inline_datum` — the validator accepts a transaction
////    whose reference input carries the expected inline datum.
//// 2. `reject_missing_reference_input` — the validator rejects a transaction
////    that has no reference inputs at all.
//// 3. `reject_wrong_value_inline_datum` — the validator rejects a transaction
////    whose reference input carries a different inline datum value.
////
//// Run all tests in this project with:
////
//// ```sh
//// aiken check
//// ```

use aiken/collection/list
use cardano/assets.{zero}
use cardano/script_context.{ScriptContext}
use cardano/transaction.{InlineDatum, Transaction}
use mocktail.{
  complete, mock_pub_key_address, mock_tx_hash, mocktail_tx, ref_tx_in,
  ref_tx_in_inline_datum,
}

/// The inline datum value that reference inputs must carry for the example
/// validator to accept a transaction.
pub const expected_datum: Data = 42

/// Core rule enforced by [`reference_datum_example`]: at least one of the
/// transaction's reference inputs must be an output carrying an inline datum
/// equal to [`expected_datum`].
pub fn accepts_reference_datum(tx: Transaction) -> Bool {
  list.any(
    tx.reference_inputs,
    fn(input) {
      when input.output.datum is {
        InlineDatum(d) -> d == expected_datum
        _ -> False
      }
    },
  )
}

/// A spending validator that only allows a transaction when one of its
/// reference inputs carries the expected inline datum.
validator reference_datum_example {
  spend(_datum: Data, _redeemer: Data, context: ScriptContext) {
    accepts_reference_datum(context.transaction)
  }

  else(_) {
    fail
  }
}

/// Outcome 1: the transaction carries a reference input with the expected
/// inline datum, so the validator accepts it.
test accept_expected_inline_datum() {
  let tx: Transaction =
    mocktail_tx()
      |> ref_tx_in(True, mock_tx_hash(0), 0, zero, mock_pub_key_address(0, None))
      |> ref_tx_in_inline_datum(True, expected_datum)
      |> complete()

  accepts_reference_datum(tx)
}

/// Outcome 2: the transaction has no reference inputs at all (both helpers are
/// called with `False`, so nothing is queued), so the validator rejects it.
test reject_missing_reference_input() {
  let tx: Transaction =
    mocktail_tx()
      |> ref_tx_in(False, mock_tx_hash(0), 0, zero, mock_pub_key_address(0, None))
      |> ref_tx_in_inline_datum(False, expected_datum)
      |> complete()

  !accepts_reference_datum(tx)
}

/// Outcome 3: the transaction carries a reference input, but its inline datum
/// has the wrong value, so the validator rejects it.
test reject_wrong_value_inline_datum() {
  let tx: Transaction =
    mocktail_tx()
      |> ref_tx_in(True, mock_tx_hash(0), 0, zero, mock_pub_key_address(0, None))
      |> ref_tx_in_inline_datum(True, 43)
      |> complete()

  !accepts_reference_datum(tx)
}
