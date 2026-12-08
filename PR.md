# Security scan w CI/CD (Trivy + Semgrep) i DAST (OWASP ZAP)

## Zadanie 3 – CI/CD

**Zmiany:**
- `.github/workflows/security-scan.yml` – budowa obrazu, skan obrazu Trivy, SAST z Semgrep (`p/security-audit`).
- `Dockerfile` – `openjdk:11-jdk-slim` zamieniony na `eclipse-temurin:11-jdk`, bo poprzedniego obrazu nie ma już na Docker Hub i build się nie wykonywał.

**Link do wykonanego joba:** [security-tests](https://github.com/Barszczyk0/task4/actions/runs/48114676096/job/147648750258)

| Narzędzie | Wynik |
|---|---|
| Trivy (SCA) | 290 podatności: 22 CRITICAL, 55 HIGH, 188 MEDIUM, 25 LOW. Wszystkie CRITICAL i HIGH są w bibliotekach Javy w `app.jar` |
| Semgrep (SAST) | 0 zgłoszeń |

## Zadanie 4 – DAST (OWASP ZAP)

Skan `zap-baseline.py` aplikacji uruchomionej w kontenerze: 0 FAIL, 11 WARN, 57 PASS. W raporcie: 0 High, 4 Medium, 6 Low, 4 Informational.

### Podatności wykryte przez DAST, a niewykryte przez SAST/SCA

| Rodzaj | Alerty ZAP | Ryzyko |
|---|---|---|
| Brak ochrony przed CSRF | brak tokenów anty-CSRF w formularzach `/students/new` i `/students/{id}` | Medium |
| Brak nagłówków bezpieczeństwa | Content-Security-Policy, ochrona przed clickjackingiem (X-Frame-Options) | Medium |
| | X-Content-Type-Options, Permissions-Policy, Cross-Origin-Embedder/Opener/Resource-Policy | Low |
| Obsługa sesji | identyfikator sesji w adresie URL (`;jsessionid=...`) | Medium |
| | ciasteczko `JSESSIONID` bez atrybutu SameSite | Low |

### Dlaczego wyniki się różnią

- **ZAP (DAST)** bada odpowiedzi HTTP działającej aplikacji, więc widzi brakujące nagłówki, atrybuty ciasteczek i formularze bez tokenów.
- **Semgrep (SAST)** szuka w kodzie niebezpiecznych wzorców. Tu problemem jest brak zabezpieczeń i domyślne zachowanie serwera, a nie konkretna linia kodu, którą reguła mogłaby dopasować.
- **Trivy (SCA)** porównuje wersje pakietów z bazą znanych podatności (CVE). Nie analizuje działania ani konfiguracji aplikacji.

Działa to też w drugą stronę: ZAP nie wykrył podatnych bibliotek znalezionych przez Trivy, bo ich wersji nie widać w odpowiedziach HTTP. Dlatego te testy się uzupełniają.
