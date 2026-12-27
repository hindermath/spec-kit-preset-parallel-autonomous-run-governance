---
description: Resume a stopped or interrupted campaign after complete revalidation.
---

Revalidate campaign manifest hash, repositories, worktrees, branches, current
authority, runner profile, worker result contracts, autonomous states,
completed handoffs, and the last trustworthy operation. Reuse verified
completed work. Retry only an unproven or incomplete operation. Reconcile
current mandatory governance deltas before scheduling.

For fail-closed routing, revalidate the campaign or worker role, exact profile
match, declared model, reasoning effort, executable, and read-only preflight.
Profile drift or preflight failure blocks new scheduling without fallback.

For schema `1.2` with required intake review, revalidate the stored result
hash, every worker input hash and applicability row, series relations, and
non-expired operator exceptions. Drift blocks new scheduling.

For consolidation, revalidate every PR against the exact expected head. Skip a
verified `Merged` worker, adopt an externally merged exact head, and classify
any drift as `NeedsRevalidation`. Retry only failed idempotent post-merge
actions from the reviewed manifest.

*DE: Bereits verifizierte Merges nicht wiederholen. Extern gemergte exakte
Heads duerfen uebernommen werden; Drift bleibt blockierend.*

## Nutzungshilfe / Reader help

DE: Mehrere autorisierte Feature-Läufe mit getrennten Arbeitskopien koordinieren. Diese Command-Erklärung ändert keine Berechtigungen oder Voraussetzungen.
Die bestehenden technischen Feldnamen und Statuswerte nicht übersetzen oder
nur zum Bestehen eines Tests verändern. Einführung, Begriffe, Beispiel,
Ergebnis und Fehlerhilfe stehen im [deutschen Leserpfad](https://github.com/hindermath/spec-kit-preset-parallel-autonomous-run-governance/blob/main/docs/user-guide.md).

EN: Coordinate multiple authorized feature runs with isolated working copies. This command explanation changes no authority or prerequisites.
Keep technical field names and states unchanged; never alter them just to pass.
See the [English reader path](https://github.com/hindermath/spec-kit-preset-parallel-autonomous-run-governance/blob/main/docs/user-guide.EN.md)
for introduction, terms, example, result and troubleshooting.

## Lokale Serien / Local series

Bei `workers[].series` die Reihenfolge im zugeordneten Arbeitsordner wahren.
Pro Schritt Eingabe, Versuch, Ergebnis und unveränderte Übergaben prüfen.
Stop hält vor dem nächsten Start an. Resume erhält frühere Versuche.
Technischer Abschluss erteilt keine Commit- oder Veröffentlichungsrechte.

For `workers[].series` keep the declared order in the assigned worktree.
Verify input, attempt, result and unchanged handoffs per step. Stop pauses
before another start. Resume retains past attempts. Technical completion
grants no commit or publication authority.

## Optionale Feature-Prüfung / Optional feature gate

Falls das vertrauenswürdige Projektprofil `security-scan-governance` aktiviert,
vor der Implementierung `speckit.security-scan-status` aufrufen. Bei fehlendem
Preset anhalten. Nach den Funktionstests jedes Features, auch bei
`LocalImplementation`, den aktuellen Stand über `speckit.security-scan` erfassen.
Den Befehl `speckit.security-scan-review` als Pflichtprüfung mit den Tokens
`Test-FeatureEvidence` und `review` deklarieren. Nur ein aktuelles `Pass`
erlaubt Abschluss und abhängige Übergabe. Ergebnis außerhalb des Prüfumfangs
unveränderlich ablegen und über `handoffPath` und `handoffSha256` referenzieren.
Vor Fortsetzung Vorgänger, Prüfsumme, Gültigkeit und Ausgangsstand prüfen.
Bei Änderungen und vor dem Merge den gemeinsamen PR-Stand neu bewerten.
Kein Admin-Bypass für technische Befunde. Ohne aktiviertes Profil bleiben
bestehende Regeln unverändert.
Bei ausstehenden Nachweisen nur abhängige Worker pausieren. Unabhängige
Serien dürfen fortfahren. Übergreifende Integritäts- und Sicherheitsstopps
bleiben verbindlich. Im Worker-Beleg die Prüfsumme mitführen und bei
Konsolidierung das Gesamtergebnis erneut prüfen.

When the trusted project profile enables `security-scan-governance`, run
`speckit.security-scan-status` before implementation. Stop if the preset is
missing. After functional tests for every feature, including
`LocalImplementation`, request the current subject via `speckit.security-scan`.
Declare `speckit.security-scan-review` as a required gate with command tokens
`Test-FeatureEvidence` and `review`. Only a current `Pass` permits completion
and dependent handoff. Store the immutable review outside the subject and
reference it through `handoffPath` and `handoffSha256`. On resume check
predecessor, digest, expiry and starting state. Reassess the combined PR
head after changes and before merge. No admin bypass for technical findings.
Existing rules remain unchanged without this profile.
Pause descendants for pending receipts. Independent series may continue.
Campaign-wide integrity and security stops still apply. Carry the digest
in worker evidence and check the combined result at consolidation.

## Dokumentationsprüfung / Documentation review

DE: Vor dem Start je Worker oder Serienschritt `documentationWrites` angeben.
Gleiche Pfade nacheinander bearbeiten. Je Feature `documentation-impact.json`
bei der Planung und am fertigen Diff prüfen. Entscheidung, betroffene und
geprüfte Dokumente, Tests und offene Aufgaben festhalten. Ergebnis 1.2 über
`documentationImpactSha256` binden. Bei Resume gültige Versuche erhalten.
Vor Übergabe und Konsolidierung gemeinsame Dateien und Verweise erneut prüfen.
Bei fehlenden, widersprüchlichen oder veralteten Belegen anhalten.

EN: Declare `documentationWrites` per worker or series step before launch.
Serialize overlapping paths. Review each feature's `documentation-impact.json`
during planning and against the final diff. Record the decision, changed and
reviewed documents, checks and follow-ups. Bind result 1.2 using
`documentationImpactSha256`. Preserve valid attempts on resume. Recheck
shared files and references before handoff and consolidation. Stop on
missing, contradictory or stale evidence.
