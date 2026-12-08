# Lab 4 Mateusz Kowalczuk

## Zadanie 3 – CI/CD z Trivy i Semgrep

Dodałem workflow `.github/workflows/security-scan.yml` w GitHub Actions. Uruchamia się po pushu na `main` lub `security-scan` oraz dla pull requestów do `main`.

- **Trivy (SCA)** – workflow buduje obraz `myapp:latest` i skanuje pakiety systemowe oraz biblioteki obrazu pod kątem znanych podatności.
- **Semgrep (SAST)** – osobny job skanuje kod źródłowy przy użyciu zestawu reguł `p/security-audit`.

W `Dockerfile` zamieniłem niedostępny obraz `openjdk:11-jdk-slim` na `eclipse-temurin:11-jre-jammy`. Gdy Maven Central zwrócił `HTTP 429` przy pobieraniu pliku POM Spring Boota, dodałem konfigurację mirrora w `maven-settings.xml`.

Oba joby zakończyły się sukcesem w [uruchomieniu Security Scan nr 6 dla PR #1](https://github.com/Ptakun123/task4/actions/runs/48149155569). Szczegóły skanów są w logach [Trivy](https://github.com/Ptakun123/task4/actions/runs/48149155569/job/147771236546) i [Semgrep](https://github.com/Ptakun123/task4/actions/runs/48149155569/job/147771235982).

![Zad3](image.png)

## Zadanie 4 – DAST z OWASP ZAP

Uruchomiłem aplikację w kontenerze na porcie `8080`, a następnie wykonałem pasywny skan `zap-baseline.py` za pomocą OWASP ZAP. Skan objął **22 adresy URL** i zakończył się wynikiem **0 FAIL, 11 WARN i 57 PASS**. W raporcie HTML znalazło się **0 High, 4 Medium, 6 Low i 4 Informational**.

![Report ZAP](image-1.png)

### Alerty wykryte przez ZAP

| Rodzaj | Alert | Ryzyko |
| --- | --- | --- |
| Ochrona przed CSRF | Brak tokenów anty-CSRF w formularzach dodawania i edycji studenta (`/students/new` i `/students/{id}`). | Medium |
| Nagłówki bezpieczeństwa | Brak `Content-Security-Policy` i nagłówka chroniącego przed clickjackingiem. | Medium |
| Nagłówki bezpieczeństwa | Brak `X-Content-Type-Options` i `Permissions-Policy`. Brakujące lub nieprawidłowe nagłówki `Cross-Origin-Embedder-Policy`, `Cross-Origin-Opener-Policy` i `Cross-Origin-Resource-Policy`. | Low |
| Obsługa sesji | Identyfikator sesji pojawił się w adresie URL jako `;jsessionid=…`. | Medium |
| Obsługa sesji | Ciasteczko `JSESSIONID` było ustawiane bez atrybutu `SameSite`. | Low |

### Porównanie wyników

ZAP wykrył problemy widoczne w działającej aplikacji. Brak `Content-Security-Policy` odczytał z nagłówków odpowiedzi HTTP, a brak tokenów anty-CSRF z wyrenderowanych formularzy. Identyfikator sesji i atrybuty ciasteczka również były widoczne w ruchu HTTP.

Semgrep analizował kod według skonfigurowanych reguł. Wykrycie brakującego zabezpieczenia zależy tu od tego, czy reguła obejmuje dany fragment kodu lub konfiguracji. Trivy sprawdzał wersje pakietów w obrazie i porównywał je z bazą znanych podatności. Te trzy skany uzupełniają się, bo obejmują kod źródłowy, zależności w obrazie i zachowanie aplikacji po uruchomieniu.
