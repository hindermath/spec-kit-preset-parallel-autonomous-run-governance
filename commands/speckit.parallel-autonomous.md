---
description: Validate and execute a permission-bounded parallel autonomous campaign.
---

## User Input

```text
$ARGUMENTS
```

Require an accepted campaign manifest, local runner-profile binding, explicit
delivery authority, and `autonomous-run-governance >= 0.6.0` in every worker
repository.

Resolve the shared project learner and accessibility policy before scheduling.
Every worker and the final consolidation must preserve the declared audience,
language order, readability, first-use terminology, prior-knowledge boundary,
and text-first dependency/status/decision/next-action contract. Provider or
runner defaults cannot weaken that policy.

Campaign schemas `1.0`, `1.1`, and `1.2` are supported. Schema `1.2` may
declare `intakeReview.required`. When true, validate the result before any
worktree or worker process is created. Require one semantic review per unique
intake content, one applicability row per worker, agreement with the manifest
DAG, and separately owned operator exceptions with reason, date, and expiry.
Store the accepted result hash in campaign state. A missing, stale, blocking,
or incomplete result schedules zero workers.

1. Validate campaign identity, topology, worker IDs, UUIDs, concurrency, DAG,
   branches, repository state, campaign and optional worker runner profiles,
   stable routing roles, fallback policy, and consolidation policy. Under
   `fail-closed`, require an exact role match plus explicit model, reasoning
   effort, executable, and successful read-only preflight before a worker
   process starts.
2. Default ambiguous authority to `LocalImplementation`.
3. Create one isolated branch and worktree per worker without switching or
   resetting normal checkouts.
4. Start no more than `maxConcurrency` workers. Execute runner arguments
   directly without shell evaluation.
5. Preserve each worker's autonomous state as authoritative. Bind its path,
   hash and documentation evidence in campaign state.
6. Continue unrelated workers after ordinary failure. Block pipeline
   descendants. Stop new scheduling on integrity, security, permission, or
   evidence failure.
7. Persist state after every scheduling and completion transition.
8. End local campaigns with validated worker results. End remote campaigns at
   the all-ready consolidation boundary; never infer merge authority.
9. Persist only declared non-secret runner metadata. Never guess a model or
   reasoning level from another agent's configuration.
10. Never replace a missing, ambiguous, or failed routed profile with another
    model. Mark the affected worker and campaign `Blocked`.

*DE: Worker-spezifische Runner-Profile duerfen das Kampagnenprofil
ueberschreiben. Die stabile Routing-Rolle muss passen; bei `fail-closed` sind
Modell, Reasoning und erfolgreicher Preflight verbindlich. Keine fremde
Agentenkonfiguration erraten.*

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
