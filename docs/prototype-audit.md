# Prototype audit

Reviewed the HTML prototype at main commit `c673da8a9e131afc0d99d56832aab96aaba0cda2`.
The inline JavaScript passed `node --check`. Findings below come from static review.
The HTML remains the reference for existing interactions.

| Prototype capability | Flutter roadmap |
| --- | --- |
| Dated dashboard, nutrition progress, and hydration add/remove | Foundation implements date selection and hydration. Nutrient progress follows the food engine. |
| Editable profiles, family switching, individual logs, adult estimates | Family milestone adds consent, distinct adult and child flows, and profile isolation. |
| Regional food search, per-portion entries, custom foods, diary deletion | Food milestone adds sourced catalog records and validated portions. |
| Weight logging, CSV import, charts, scenario projection and history | Analytics milestone adds date validation, duplicate handling, and clearly labeled scenarios. |
| Nutrition CSV, complete backup and local reset | Export and deletion require explicit scope and verification in the security milestone. |
| Rules-based coaching | Coaching milestone adds age-appropriate and culturally relevant suggestions. |

## Findings

- The target formula runs for every profile. Age and anthropometric inputs require validation, and child profiles need a separate habits-only experience.
- The bundled food list assigns nutrient values without provenance or documented serving assumptions. Replace its data with licensed, traceable records before displaying results to users.
- Health and family entries share a browser local storage document. Durable storage requires an approved encrypted design and profile isolation.
- Weight CSV validation relies on permissive date parsing. Use strict calendar validation and report duplicate or rejected rows.
- Static energy-balance projections require uncertainty and adult eligibility checks.
- The current hydration port keeps per-date totals in memory. The UI describes when those entries clear.
