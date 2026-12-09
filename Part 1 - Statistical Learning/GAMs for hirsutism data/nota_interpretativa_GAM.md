# Nota interpretativa — Output GAM (`mgcv`)

Riferimento rapido per leggere `summary(gam_model)` e `gam.check()`.

---

## 1. `summary.gam()` — Parametric coefficients

Sono i termini **non smooth**: intercetta, fattori (es. `Treatment`), termini lineari.

- Test = `t-test` standard sul coefficiente, **condizionale** a tutti gli altri termini del modello.
- Per un `factor`: ogni riga è il livello **vs il livello di riferimento** (qui `Treatment0`). Es. `Treatment1 = -4.2` → quel gruppo ha in media 4.2 punti in meno del riferimento.
- `Pr(>|t|)` piccolo → quel termine contribuisce, dati gli altri.

## 2. `summary.gam()` — Approximate significance of smooth terms

Una riga per ogni `s()` / `te()`.

| Colonna | Cosa dice |
|---|---|
| `edf` | flessibilità **usata** dopo la penalizzazione |
| `Ref.df` | df di riferimento per il test (≈ edf) |
| `F` | statistica del test |
| `p-value` | test di H0: "lo smooth è piatto / nessun effetto", **condizionale** agli altri termini |

**Lettura dell'`edf`** (il numero più importante):
- `edf ≈ 1` → effetto **lineare** (lo smooth è collassato su una retta).
- `edf > 1` → c'è **curvatura**; più alto = più *wiggly*.
- `edf` vicino a `k'` → attenzione, la base potrebbe essere il vincolo (→ vedi §4).

> `p-value` qui = **significatività** del termine. NON è lo stesso della tabella k (§4), che è tutt'altra cosa.

## 3. `summary.gam()` — Righe di qualità del fit

- `R-sq.(adj)` → proporzione di varianza spiegata (aggiustata). Bassa = fit povero.
- `Deviance explained` → generalizzazione dell'R²; per `gaussian` ≈ R² non aggiustato.
- `Scale est.` → varianza residua stimata (σ²) nel caso gaussiano.
- `-REML` → valore dello score di stima dei parametri di smoothing.
  - ⚠️ **NON confrontare direttamente i `-REML` tra modelli con struttura parametrica (fixed effects) diversa.** Per confrontare modelli usa `AIC()` o `anova(..., test = "F")` su modelli nested. Lo score REML da solo non è una misura di confronto affidabile.

---

## 4. `gam.check()` — Tabella della basis dimension `k`

Header: *"Low p-value (k-index<1) may indicate that k is too low, especially if edf is close to k'."*

**Domanda a cui risponde:** la `k` scelta era abbastanza grande? — NON dice se il termine è importante (quello è §2).

| Colonna | Cosa dice |
|---|---|
| `k'` | massimo edf disponibile = basis dim − 1 vincolo (default `k=10` → `k'=9`). È il **tetto** della curvatura. |
| `edf` | flessibilità effettivamente usata |
| `k-index` | ≈ rapporto (varianza da residui adiacenti) / (varianza residua complessiva). `< 1` → residui vicini correlati → possibile struttura non catturata. |
| `p-value` | per randomizzazione; basso → struttura residua → forse `k` troppo bassa. |

**Regola di decisione (congiunta):** preoccupati solo se
> `p-value` basso **E** `k-index < 1` **E** `edf` vicino a `k'`.

- Se `edf` è **lontano** da `k'` (es. `edf=1`, `k'=9`) → lo smooth aveva flessibilità in abbondanza e ha scelto di non usarla → la base **non** è il vincolo, qualunque cosa dica il k-index. Linearità = risultato **genuino**.
- Se `edf` **preme contro** `k'` → la penalità voleva più curvatura → **aumenta `k` e rifitta**.
- `k-index` poco sotto 1 ma `p-value` alto = fluttuazione, nessun allarme.
- Il `p-value` è simulato → può oscillare tra esecuzioni.

**Dubbio borderline → test pratico:** raddoppia `k` e rifitta. Se `edf` e fit non cambiano, la `k` originale andava bene.

---

## 5. Refinement: backward elimination *one-at-a-time*

Procedura corretta (non rimuovere tutto in blocco):

1. Fit del full model.
2. Individua il termine **meno significativo** = `p-value` più alto.
3. Rimuovi **solo quello** → **rifitta**.
4. Rileggi la `summary`: i `p-value` sono cambiati (sono **condizionali** agli altri termini).
5. Ripeti finché tutti i termini rimasti sono significativi.

**Perché:** il `p-value` non è assoluto, dipende da quali altri termini sono nel modello. Con predittori **correlati**, una variabile può sembrare non significativa accanto al suo "gemello" e tornare significativa quando l'altro viene rimosso. La rimozione in blocco non lo mostrerebbe mai.

**Per i GAM:** uno `s()` penalizzato si riduce a `edf≈1` ma resta nel modello; "rimuovere" = toglierlo dalla formula e rifittare (oppure usare `select = TRUE` per la shrinkage automatica).

---

## 6. Gotchas da ricordare all'esame

- §2 `p-value` = **importanza** del termine; §4 `p-value` = **adeguatezza della base**. Due cose diverse.
- `edf ≈ 1` ≠ termine inutile: è lineare ma può essere molto significativo.
- Confronto tra modelli → `AIC()` o `anova(test="F")` (nested), **non** lo score REML grezzo.
- `te()` invece di `s()` / `s(x1,x2)` quando le variabili hanno **scale molto diverse** (penalità separata per dimensione).
- Selezione guidata dai `p-value` → ricordare il caveat di **post-selection inference**: i `p-value` finali perdono l'interpretazione nominale.
