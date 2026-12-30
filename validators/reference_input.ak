use cardano/assets.{from_lovelace}
use cardano/transaction.{InlineDatum, OutputReference, Transaction, find_input}
use mocktail.{
  complete, mock_pub_key_address, mock_tx_hash, mock_utxo_ref, mocktail_tx,
  ref_tx_in, ref_tx_in_inline_datum,
}

// The referenced configuration must contain version 1.
validator version_gate(config: OutputReference) {
  spend(
    _datum: Option<Data>,
    _redeemer: Data,
    _own_ref: OutputReference,
    tx: Transaction,
  ) {
    when find_input(tx.reference_inputs, config) is {
      Some(input) -> input.output.datum == InlineDatum(1)
      None -> False
    }
  }

  else(_) {
    fail
  }
}

fn fixture(include_config: Bool, version: Int) -> Transaction {
  mocktail_tx()
    |> ref_tx_in(
        include_config,
        mock_tx_hash(0),
        0,
        from_lovelace(2_000_000),
        mock_pub_key_address(0, None),
      )
    |> ref_tx_in_inline_datum(include_config, version)
    |> complete()
}

fn accepts(tx: Transaction) -> Bool {
  let config = mock_utxo_ref(0, 0)
  let own_ref = mock_utxo_ref(1, 0)
  version_gate.spend(config, None, Void, own_ref, tx)
}

test accepts_expected_version() {
  accepts(fixture(True, 1))
}

test rejects_missing_reference_input() {
  !accepts(fixture(False, 1))
}

test rejects_wrong_version() {
  !accepts(fixture(True, 2))
}
