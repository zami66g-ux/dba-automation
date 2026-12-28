# DBA Automation – DBAD26

En simulerad databasdriftmiljö för kursen Automation och skripting.
Alla data, loggar och konfigurationsvärden är fiktiva. Ingen databashanterare behövs.

## Startfiler
- `logs/demo.log`: demonstrationslogg för lärarens exempel.
- `logs/database.log`: loggfil för studentens praktiska arbete.
- `config/database.conf`: simulerad konfiguration.
- `data/`: fiktiva CSV-filer för backupövningar.

## Körinstruktioner
Komplettera denna del med instruktioner för dina egna skript och playbooks under kursen.
Kör kommandon från projektets rotkatalog om inget annat anges.

Publicera aldrig autentiseringsuppgifter, känslig information eller verkliga personuppgifter.


## L1 – Bash och automatiserad logganalys

### Syfte

Syftet är att automatisera analysen av databasloggar genom att identifiera ERROR-poster och spara dem i en rapport.

### Demonstrationsskript

`scripts/analyze-demo.sh` analyserar demonstrationsloggen.

Kör skriptet:

```bash
./scripts/analyze-demo.sh
```

- Input: `logs/demo.log`
- Output: `reports/demo-errors.txt`

### Logganalysskript

`scripts/analyze-log.sh` identifierar rader med loggnivån ERROR och sparar resultatet i en rapport.

Kör skriptet med standardloggen:

```bash
bash scripts/analyze-log.sh
```

- Input: `logs/database.log`
- Output: `reports/errors.txt`

Det går även att ange en annan loggfil som argument:

```bash
bash scripts/analyze-log.sh logs/demo.log
```

### Funktionalitet

- Använder variabler för fil- och katalogsökvägar.
- Skapar rapportkatalogen automatiskt om den saknas.
- Filtrerar rader med loggnivån ERROR.
- Skriver över rapporten vid varje lyckad analys för att undvika dubbletter.
- Räknar och skriver ut antalet identifierade ERROR-poster.
- Kontrollerar att loggfilen finns och är läsbar.
- Hanterar fel vid skapande av rapportkatalogen.
- Hanterar fel från grep.
- Accepterar en alternativ loggfil som argument.

### Testresultat

| Test | Förväntat resultat | Faktiskt resultat |
| --- | --- | --- |
| database.log | 5 ERROR-poster | 5 ERROR-poster |
| demo.log | 2 ERROR-poster | 2 ERROR-poster |
| Saknad loggfil | Felmeddelande, exit code 1 | Godkänt |
| Loggfil utan ERROR-poster | 0 ERROR-poster, exit code 0 | Godkänt |
| Upprepad körning | Inga dubbletter | Godkänt |
| Saknad rapportkatalog | Katalogen skapas automatiskt | Godkänt |

### Exit codes

- `0`: Analysen har genomförts utan körfel, även om inga ERROR-poster hittades.
- `1`: Ett fel har inträffat vid analysen eller förberedelserna.

### Versionshantering

Git används för att dokumentera och följa projektets utveckling. Genererade rapporter exkluderas från versionshanteringen genom `.gitignore`.

### Testresultat

| Test | Förväntat resultat | Faktiskt resultat |
| --- | --- | --- |
| database.log | 5 ERROR-poster | 5 ERROR-poster |
| demo.log | 2 ERROR-poster | 2 ERROR-poster |
| Saknad loggfil | Felmeddelande, exit code 1 | Godkänt |
| Loggfil utan ERROR-poster | 0 ERROR-poster, exit code 0 | Godkänt |
| Upprepad körning | Inga dubbletter | Godkänt |
| Saknad rapportkatalog | Katalogen skapas automatiskt | Godkänt |


### Reflektion

**Varför är det värdefullt att automatisera logganalys?**

Genom att automatisera logganalysen kan en DBA spara tid och minska risken för mänskliga fel. I stället för att manuellt gå igenom loggfiler identifierar skriptet ERROR-poster och sparar dem i en rapport. Detta gör det enklare att upptäcka problem och underlättar felsökningen.

**Varför är det viktigt att skriptet kan köras flera gånger?**

Loggfiler uppdateras kontinuerligt och behöver därför analyseras regelbundet. I mitt skript används `>` för att skriva över den tidigare rapporten vid varje körning. På så sätt undviks dubbletter och rapporten visar det aktuella resultatet.

**Varför är versionshantering viktigt?**

Versionshantering med Git gör det möjligt att följa ändringar i koden och återgå till tidigare versioner vid behov. Under arbetet har jag använt flera commits för att dokumentera utvecklingen av skriptet steg för steg. Detta skapar en tydlig struktur och underlättar både felsökning och samarbete.


## L2 – Automatiserade driftuppgifter

### Syfte

Syftet med denna del är att automatisera driftuppgifter med Bash, med fokus på säkerhetskopiering, återställning och konfigurationshantering.

### Backup och återställning

Skriptet `scripts/backup-demo.sh` skapar en komprimerad säkerhetskopia av katalogerna `data/` och `config/`. Varje säkerhetskopia sparas i en katalog med en tidsstämpel.

Kör skriptet från projektroten:

```bash
bash scripts/backup-demo.sh
```

Säkerhetskopiorna sparas i katalogen `backups/`.

Manuell återställning har testats genom att extrahera ett arkiv till en separat katalog och jämföra de återställda filerna med originalfilerna med hjälp av `diff`.

### Konfigurationshantering – demonstration

Skriptet `scripts/configure-demo.sh` ändrar loggningsnivån från `INFO` till `WARNING`.

```bash
bash scripts/configure-demo.sh
```

### Eget konfigurationsskript – examination 1.2

Skriptet `scripts/configure.sh` ändrar inställningen `backup_enabled` från `false` till `true` i konfigurationsfilen.

Kör skriptet från projektroten:

```bash
bash scripts/configure.sh
```

**Indata:** `config/database.conf`

**Resultat:** `backup_enabled=true`

**Säkerhetskopia:** `backups/database-before-backup.conf`

Övriga inställningar i konfigurationsfilen förblir oförändrade.

### Testresultat

| Test | Resultat |
|---|---|
| Skapa säkerhetskopia | Lyckades |
| Återställa och jämföra filer | Lyckades |
| Upprepad körning av backupskript | Separata säkerhetskopior skapades |
| Ändra loggningsnivå | INFO ändrades till WARNING |
| Aktivera backupinställning | false ändrades till true |
| Kontrollera övriga inställningar | Oförändrade |
| Upprepad konfigurationsändring | Samma värde, men filen skrevs om |
| Grep exit codes | 0, 1 och 2 verifierades |

### Förbättringsmöjligheter

Grundlösningen fungerar, men vid upprepad körning skrivs konfigurationsfilen om trots att inställningen redan har rätt värde. Även den tidigare säkerhetskopian ersätts.

Skriptet kan därför förbättras genom att kontrollera det befintliga värdet innan en ändring genomförs samt genom att införa validering och tydligare felhantering.


### VG – Förbättrad konfigurationshantering

Konfigurationsskriptet har vidareutvecklats för att förbättra flexibilitet, säkerhet och tillförlitlighet.

Förbättringar:

- Stöd för argument med standardvärden.
- Validering av tillåtna värden (true och false).
- Kontroll av filens existens samt läs- och skrivbehörighet.
- Kontroll av att konfigurationsnyckeln förekommer exakt en gång.
- Idempotens genom att undvika ändringar när rätt värde redan finns.
- Unika säkerhetskopior som inte skriver över tidigare kopior.
- Användning av en temporär fil för säkrare konfigurationsändringar.

#### Körinstruktioner

Standardkörning från projektroten:

```bash
bash scripts/configure.sh
```

Körning med argument:

```bash
bash scripts/configure.sh config/database.conf true
```

Unika säkerhetskopior sparas i `backups/database-before.*`.

### VG – Förbättrad logganalys

Logganalysskriptet har vidareutvecklats för att hantera tekniska fel utan att skriva över en tidigare fungerande rapport.

Skriptet använder en temporär rapportfil och ersätter den befintliga rapporten först när analysen och räkningen av ERROR-rader har lyckats.

Grep-kommandots exit codes hanteras enligt följande:

- 0: ERROR-rader hittades.
- 1: Inga ERROR-rader hittades. En tom rapport skapas.
- Större än 1: Ett tekniskt fel har uppstått. Tidigare rapport bevaras.

### VG – Testresultat

| Test | Resultat |
|---|---|
| Konfigurationsändring med argument | Lyckades |
| Ogiltigt värde | Avvisades |
| Saknad konfigurationsfil | Avvisades |
| Saknad konfigurationsnyckel | Avvisades |
| Duplicerad konfigurationsnyckel | Avvisades |
| Nekad skrivbehörighet | Avvisades |
| Upprepad konfigurationskörning | Ingen onödig ändring |
| Unika säkerhetskopior | Verifierades |
| Standardlogg | 5 ERROR-rader |
| Alternativ logg | 2 ERROR-rader |
| Logg utan ERROR-rader | Tom rapport, exit code 0 |
| Saknad loggfil | Exit code 1 |
| Nekad läsbehörighet för loggfil | Exit code 1 |
| Simulerat tekniskt grep-fel | Exit code 1 |
| Bevarande av tidigare rapport vid fel | Verifierades med diff |
| Borttagning av temporär rapport vid simulerat grep-fel | Verifierades |

Testerna genomfördes i Bash på macOS med simulerade konfigurations- och loggfiler.


### Schemaläggning och loggning

Cron kan användas för att automatisera återkommande driftuppgifter, exempelvis säkerhetskopiering varje natt klockan 02:00.

Loggning testades manuellt från projektroten med följande kommando:

```bash
bash scripts/backup-demo.sh >> backups/run.log 2>&1
```

Kommandot sparar både standardutdata och felmeddelanden i samma loggfil utan att skriva över tidigare loggmeddelanden.

Tillgängligt diskutrymme kontrollerades med:

```bash
df -h .
```

Backupkörningen lyckades med exit code 0. Ingen automatisk schemaläggning aktiverades.

### Reflektion – L2

#### Varför är det viktigt att testa återställning av en säkerhetskopia?

Att skapa en säkerhetskopia innebär inte automatiskt att informationen kan återställas. Genom att testa återställningen kan man kontrollera att säkerhetskopian är användbar och att informationen överensstämmer med originalet.

#### Varför bör konfigurationen kontrolleras före och efter en ändring?

Genom att kontrollera konfigurationen före och efter en ändring kan man säkerställa att rätt inställning har ändrats och att övriga inställningar förblir oförändrade. Detta minskar risken för oavsiktliga förändringar och driftproblem.

#### Varför är idempotens viktigt?

Idempotens innebär att ett skript kan köras flera gånger med samma önskade resultat. Genom att undvika onödiga ändringar när konfigurationen redan har rätt värde minskar risken för fel och onödiga säkerhetskopior.

#### Varför är det viktigt att skilja mellan olika exit codes från grep?

Exit code 0 innebär att en matchning hittades, medan exit code 1 innebär att ingen matchning hittades. En exit code större än 1 indikerar ett tekniskt fel. Det är viktigt att skilja mellan dessa situationer eftersom en logg utan ERROR-rader inte är samma sak som en misslyckad logganalys.

#### Vad kan hända om ett automatiserat skript körs från fel katalog eller med otillräckliga behörigheter?

Skriptet kan misslyckas med att hitta, läsa eller ändra filer. Genom att kontrollera sökvägar, filbehörigheter och exit codes kan sådana problem upptäckas och hanteras på ett kontrollerat sätt.
