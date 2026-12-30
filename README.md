<div align="center">
  <hr/>
    <h2 align="center" style="border-bottom: none"><img style="position: relative; top: 0.25rem;" src="https://raw.githubusercontent.com/sidan-lab/brand_assets/main/sidan_square.png" alt="Aiken" height="30" /> Vodka - Library for Aiken Development</h2>

[![Licence](https://img.shields.io/github/license/sidan-lab/vodka)](https://github.com/sidan-lab/vodka/blob/main/LICENSE)
[![Continuous Integration](https://github.com/sidan-lab/vodka/actions/workflows/build_docs.yml/badge.svg?branch=main)](https://github.com/sidan-lab/vodka/actions/workflows/build_docs.yml)
[![Twitter/X](https://img.shields.io/badge/Follow%20us-@sidan__lab-blue?logo=x)](https://x.com/sidan_lab)

  <hr/>
</div>

Vodka is a library build for [Aiken](https://aiken-lang.org/) development. It offers:

1. [Cocktail](https://sidan-lab.github.io/vodka/cocktail.html) - Validating utils in writing on-chain code in aiken
2. [Mocktail](https://sidan-lab.github.io/vodka/mocktail.html) - Unit test utils for easy building mock value for unit test

## Start mixing

Simply run

```sh
aiken add sidan-lab/vodka --version 0.1.23
```

or putting the below in you `aiken.toml`

```toml
[[dependencies]]
name = "sidan-lab/vodka"
version = "0.1.23"
source = "github"
```

## Version

Vodka is now upgraded to support latest PlutusV3 with latest version, if you want to use the old version compatible for legacy aiken version, please refer to below's table

| Vodka      | Aiken Compiler | `aiken-lang/stdlib` |
| ---------- | -------------- | ------------------- |
| 0.1.23     | ^v1.1.9        | v2.2.0              |
| 0.1.6      | ^v1.1.5        | v2.1.0              |
| 0.0.1-beta | v1.0.29-alpha  | v1.9.0              |

## Vodka is pure and simple

For your transaction.

```rs
let Transaction { inputs, outputs, extra_signatories, .. } = context.transaction
```

Locating inputs & outputs:

```rs
when (inputs_at(inputs, target_address), outputs_at(outputs, target_address)) is {
  ([only_input], [only_output]) -> ...
  _ -> False
}
```

Checking signature with:

```rs
key_signed(extra_signatories, key_hash_required)
```

## Imports and function groups

All onchain utility functions can be imported from `cocktail` and are grouped with a naming convention of `vodka_<type>`.

```ak
use cocktail.{<the_util_fn>}
```

| Type                                 | Naming Convention                         |
| ------------------------------------ | ----------------------------------------- |
| Address                              | `vodka_address.{<the_util_fn>}`           |
| Value                                | `vodka_value.{<the_util_fn>}`             |
| transaction.extra_signatories        | `vodka_extra_signatories.{<the_util_fn>}` |
| transaction.inputs                   | `vodka_inputs.{<the_util_fn>}`            |
| transaction.mints                    | `vodka_mints.{<the_util_fn>}`             |
| transaction.outputs                  | `vodka_outputs.{<the_util_fn>}`           |
| transaction.redeemers                | `vodka_redeemers.{<the_util_fn>}`         |
| transaction.validity_range           | `vodka_validity_range.{<the_util_fn>}`    |
| ByteArray and Int conversion & utils | `vodka_converter.{<the_util_fn>}`         |

## Taste it before vodka cocktail, mocktail can be mixed, blended and Mesh

Building unit testing in vodka, easily indicating how you should build in [whisky](https://whisky.sidan.io/) and [Mesh](https://meshjs.dev/).

You can taste if your transaction can pass your aiken contract validation:

```rs
# Mock transaction
let mock_tx: Transaction = mocktail_tx()
    ...
    |> required_signer_hash(is_key_provided, mock_pub_key_hex(1))
    |> complete()
```

Then move it to blend a whisky:

```rs
let mut tx = MeshTxBuilder::new_core()
tx.spending_plutus_script_v2()
  ...
  .required_signer_hash(key_hash)
  .complete(None)

```

Or Mesh:

```ts
const txBuilder = new MeshTxBuilder();
await txBuilder
  ...
  .requiredSignerHash(keyHash)
  .complete();
```

### Test an inline datum on a reference input

The [reference input example](validators/reference_input.ak) tests a spending
validator that reads a configuration UTxO without spending it. The validator
looks up the configured transaction ID and output index in
`tx.reference_inputs` and accepts only the inline integer `1`.

From the repository root, run all three cases with Aiken v1.1.9:

```sh
aiken check -D -m 'reference_input.{}'
```

| Fixture | Validator result |
| --- | --- |
| `fixture(True, 1)` | Accepts the expected version |
| `fixture(False, 1)` | Rejects the missing reference input |
| `fixture(True, 2)` | Rejects the wrong version |

In the fixture, `ref_tx_in` queues the reference input. Call
`ref_tx_in_inline_datum` immediately afterwards to attach the version to that
input. Both helpers skip their step when the flag is `False`. Finally,
`complete()` returns the transaction passed to `version_gate.spend`.
The two rejection tests assert that the handler returns `False`, so all
three tests should pass.

## CIP Support

All CIP supporting utility can be imported under `cip`

```rs
use cip.{cip68_100}

let reference_token_name = cip68_100(asset_name)
```

## Documentation

Please refer to the [hosted documentation](https://sidan-lab.github.io/vodka/).

![Alt](https://repobeats.axiom.co/api/embed/54410212b620c3299be792bde8965a3371348895.svg "Repobeats analytics image")
