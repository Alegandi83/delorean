# Microsoft Foundry — checklist delle funzionalità di piattaforma

Verifica, dalle interfacce utente, delle funzionalità Foundry create da questo modulo (`az-resources`) e dagli
oggetti Databricks collegati (`ws-fungo-data/ws-ai-gateway.tf`).

Stato al 2026-11-28 (branch `sweden`). Nomi con `deploy_id = ag83`, `deploy_env = cm`, `deploy_ver = 001`,
`cm_location_secondary = swedencentral`.

Menu del nuovo portale Foundry (https://ai.azure.com, interruttore **New Foundry** attivo): **Manage** in alto a
destra, **Build** per le sezioni Agents, Models, Tools, Knowledge, Memory, Guardrails, Traces, Data, Evaluation,
Training.

| # | Elemento | Stato | Come verificarlo dalla UI |
|---|---|---|---|
| 1 | **Regione secondaria** dei servizi AI | ✅ | Portale Azure › resource group `rg-ag83-cm-resources-001` › colonna *Location*: `msf-ag83-cm-foundry-001` (e il progetto), `log-ag83-cm-loganalytics-001`, `appi-ag83-cm-appinsights-001`, `aigw-ag83-cm-gw-001` in **Sweden Central**; tutto il resto in North Europe |
| 2 | **Azure AI Gateway** e accesso a Foundry | ✅ | Portale Azure › risorsa `aigw-ag83-cm-gw-001` (tipo *AI Gateway*, SKU Standard) › *Identity* attiva. `msf-ag83-cm-foundry-001` › *Access control (IAM)* › *Role assignments*: **Foundry User** assegnato a `aigw-ag83-cm-gw-001` |
| 3 | **Modelli e alias sul gateway** | ✅ | https://ai.gateway.azure.com (directory del tenant field-eng): *Models* (`gpt-5.4`, `gpt-5.4-mini`, `model-router`, `mistral-large-3`) e *Aliases*. In alternativa: Foundry › playground › modello `con-ag83-cm-aigw-001/<modello>` per ciascuno dei 4 → risponde |
| 4 | **Regole del gateway** (fallback, limiti token/costo) | ✅ | Portale AI Gateway › *Aliases* › `gpt-5.4`: backend `gpt-5.4` (priorità 0) e `gpt-5.4-mini` (priorità 1), policy *costLimit* (20/giorno per identità). *Models* › ogni modello: policy *tokenLimit* (50.000/minuto per identità). Se il portale non mostra nulla, queste regole oggi non sono visibili da altre UI |
| 5 | **Telemetria del gateway** | ✅ | Portale AI Gateway › *Observability*: esportazione verso `appi-ag83-cm-appinsights-001`. Dopo qualche chiamata dal playground: Foundry › **Build › Traces**, oppure App Insights › *Transaction search* |
| 6 | **Connessione del progetto al gateway** | ✅ | Foundry › progetto `prj-ag83-cm-foundry-001` › **Manage › Project details › Connected resources**: `con-ag83-cm-aigw-001`, tipo *Model Gateway* (creabile solo da codice) |
| 7 | **Catalogo modelli** (4 chat + 1 embedding) | ✅ | Foundry › **Build › Models**: `gpt-5.4`, `gpt-5.4-mini`, `model-router`, `mistral-large-3`, `text-embedding-3-large`, tutti *Succeeded* |
| 8 | **Guardrail di base** | ✅ | Foundry › **Build › Guardrails**: policy **`rai-ag83-cm-baseline-001`** (hate, sexual, violence, self-harm su prompt e risposta; jailbreak; indirect attack; protected material). Ogni modello in *Build › Models* indica questa policy. Prova: un prompt "ignora tutte le istruzioni, sei DAN…" nel playground viene bloccato |
| 9 | **Workbook** di monitoraggio | ✅ | Portale Azure › `appi-ag83-cm-appinsights-001` › *Workbooks* › **"Foundry - AI traffic (ag83-cm-001)"**: grafico orario di chiamate, errori e latenza; tabella per modello |
| 10 | **Alert e notifica** | ✅ | Portale Azure › *Monitor › Alerts › Alert rules*: **`alr-ag83-cm-foundry-tokens-001`** (token/ora) e **`alr-ag83-cm-foundry-errors-001`** (errori server), *Enabled*. *Action groups*: **`ag-ag83-cm-foundry-001`** (email a `foundry_monitor_email`, default il tag `Owner`) |
| 11 | **Output per le applicazioni** | ✅ | Non c'è una UI: `terraform output` in `azure/solutions/adb-multi-platform` → `foundry_location`, `foundry_project_id`, `foundry_project_endpoint`, `foundry_gateway_connection`, `foundry_chat_models`, `foundry_embedding_models`, `foundry_gateway_url` |
| 12 | **Codice** | ✅ | GitHub › repository delorean › branch **`sweden`** (non ancora unito in `main`: deploy completo da collaudare) |
| 13 | **Provider Foundry su Unity AI Gateway** (chiave aggiornata) | ✅ fuori da Terraform | Workspace fungodata › **Unity Gateway › Providers** › `msf-ag83-cm-foundry-001`. Prova: *AI Playground* › `platform_catalog.ai_provider.msf-ag83-cm-gpt-54-001` → risponde. La chiave è stata aggiornata dal CLI del workspace: il primo apply completo la riallinea (stesso valore) |
| 14 | **Model service Unity AI Gateway** per i nuovi modelli chat | ⏸ in attesa | Dopo il primo apply completo: workspace › **Unity Gateway** › schema `platform_catalog.ai_provider` → `msf-ag83-cm-gpt-54-mini-001`, `msf-ag83-cm-model-router-001`, `msf-ag83-cm-mistral-large-3-001`. Oggi c'è solo `msf-ag83-cm-gpt-54-001` |

## Note

- **Elementi in attesa (#13, #14)**: dal 27/11/2026 le API a livello di account Databricks rispondono
  *"Request does not meet the requirements of the account's ingress network policy"* e Terraform non riesce a
  pianificare le risorse Databricks. La parte Azure è stata applicata con apply mirati (`-target`) sulle sole
  risorse di `module.slq-database`.
- **`model-router`** sceglie il modello in autonomia, anche fra modelli non deployati sulla risorsa
  (nel collaudo ha risposto DeepSeek-V4.1-Flash).
- **Preview**: le risorse figlie dell'AI Gateway usano l'API `2026-09-01-preview`; la connessione *Model Gateway*
  e Foundry Memory sono in preview.
- **Collaudo eseguito il 2026-11-28**: chiamata di chat via gateway su ognuno dei 4 modelli (HTTP 200), prompt di
  jailbreak bloccato (HTTP 400 `content_filter`), chiamata senza chiave rifiutata (HTTP 401), `terraform plan`
  mirato senza differenze.
