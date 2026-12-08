# Zadanie 1

- Zbudowałem obraz `docker build -t myapp:latest .`
- Przeskanowałem obraz Trivy uruchomionym w Dockerze (`aquasec/trivy` z podmontowanym `docker.sock`) i zapisałem wynik do pliku:
  ```shell
  docker run --rm \
      -v /var/run/docker.sock:/var/run/docker.sock \
      -v "$(pwd)/trivy":/out \
      aquasec/trivy image --format table --output /out/trivy-report.txt myapp:latest
  ```
- Raport jest w folderze `trivy/`: `trivy-report.txt`
- Trivy wykrył 290 podatności (22 CRITICAL, 55 HIGH) - wszystkie krytyczne i wysokie dotyczą bibliotek Javy w `app.jar`, system bazowy ma tylko MEDIUM/LOW

# Zadanie 2

- Uruchomiłem Semgrep w Dockerze (`returntocorp/semgrep`, domyślny zestaw reguł community) i zapisałem wynik do pliku:
  ```shell
  docker run --rm -v "$(pwd)":/src returntocorp/semgrep semgrep scan \
      --exclude trivy --exclude semgrep \
      --text-output=/src/semgrep/semgrep-report.txt
  ```
- Raport jest w folderze `semgrep/`: `semgrep-report.txt`
- Semgrep wykrył 13 problemów (2 ERROR, 11 WARNING) - ERROR to brak `USER` w dwóch plikach Dockerfile (kontener działa jako root), WARNING to głównie potencjalnie niebezpieczne wyrażenia regularne w zewnętrznych bibliotekach JS

# Zadanie 3

- Dodałem workflow `.github/workflows/security-scan.yml`, który uruchamia się przy pushu do gałęzi `TBO/lab4`
- Job **Trivy scan** (SCA): buduje obraz Dockera i skanuje go pod kątem podatności w systemie i bibliotekach
- Job **Semgrep scan** (SAST): skanuje kod źródłowy pod kątem potencjalnych błędów bezpieczeństwa
- Wyniki obu skanów widać w logach jobów i można je pobrać jako artefakty (`trivy-report`, `semgrep-report`)

# Zadanie 4

- Uruchomiłem aplikację `docker run -p 8080:8080 myapp:latest` i sprawdziłem, że działa pod `http://localhost:8080`
- Uruchomiłem OWASP ZAP baseline w Dockerze:
  ```shell
  docker run -u zap -v "$(pwd)/zap":/zap/wrk/:rw zaproxy/zap-stable zap-baseline.py \
      -t http://host.docker.internal:8080 -r zap_report.html
  ```
- Raport jest w folderze `zap/`: `zap_report.html`
- ZAP zgłosił 14 alertów - 4 Medium, 6 Low, 4 Informational (brak High)

**Co wykrył DAST (ZAP), a czego nie wykryły SAST/SCA:**
- Brak nagłówków bezpieczeństwa HTTP: `Content-Security-Policy`, anti-clickjacking (`X-Frame-Options`), `X-Content-Type-Options`, `Permissions-Policy`, `Cross-Origin-*-Policy`
- Brak tokenów anty-CSRF w formularzach (`/students/new`, edycja studenta)
- Identyfikator sesji w URL (`;jsessionid=...`) oraz cookie sesyjne bez atrybutu `SameSite`

**Dlaczego wyniki się różnią:**
- Trivy (SCA) sprawdza tylko wersje pakietów i bibliotek względem bazy CVE
- Semgrep (SAST) szuka w kodzie niebezpiecznych fragmentów, ale nie wykryje, że czegoś w nim brakuje (np. nagłówków bezpieczeństwa czy ochrony CSRF), ani nie widzi, jak aplikacja zachowuje się po uruchomieniu
- ZAP (DAST) testuje działającą aplikację z zewnątrz przez HTTP, więc widzi realne odpowiedzi serwera (nagłówki, cookies, sesje, formularze), ale nie widzi kodu ani wersji bibliotek - dlatego nie wykrył tego, co znalazły Trivy i Semgrep, bo służy do innego rodzaju testów
- Każde z narzędzi dba o bezpieczeństwo na innym poziomie (zależności, kod, działająca aplikacja), dlatego się uzupełniają
