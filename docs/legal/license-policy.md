# License policy

## This project

- **Posture:** open source
- **The project's license:** MIT (see [`LICENSE`](../../LICENSE))
- **Where the source lives / who may use it:** the source is public at
  <https://github.com/dragoscv/metu>; anyone may use, modify and redistribute it
  under the MIT terms.

## Dependency licenses

| Bucket        | Licenses                                                                    | Action            |
| ------------- | --------------------------------------------------------------------------- | ----------------- |
| **Allowed**   | MIT, ISC, BSD-2-Clause, BSD-3-Clause, Apache-2.0, 0BSD, CC0-1.0             | use freely        |
| **Review**    | MPL-2.0, LGPL-2.1, LGPL-3.0, EPL-2.0, CDDL-1.0                              | ask before adding |
| **Forbidden** | GPL-2.0, GPL-3.0, AGPL-3.0, SSPL, BUSL-1.1, proprietary "no redistribution" | do not add        |

## Obligations we carry

- **Attribution** - keep the third-party notices file current (regenerate it in CI).
- **Copyleft** - if a review-bucket license is approved, record the conditions it places on us.
- **Source availability** - state whether any part must be published, and where.

## How this is enforced

- `license` field is a valid SPDX id in every manifest.
- An SBOM (SPDX preferred for licenses) is generated in CI.
- A check fails when a new dependency arrives with a forbidden license.
