## Zadanie 3

### Wprowadzone zmiany:

1. Dodano automatyczny workflow GitHub Actions `.github/workflows/security-scan.yml`, który realizuje:
    - Budowanie obrazu kontenerowego `myapp:latest`,
    - Skanowanie zależności kodu oraz warstw kontenera pod kątem znanych podatności **SCA** przy użyciu **Trivy**,
    - Statyczną analizę bezpieczeństwa kodu **SAST** przy użyciu **Semgrep** (`p/security-audit`).
2. Zaktualizowano nieaktualne i wycofane obrazy bazowe w pliku `Dockerfile` na oficjalne, stabilne wydania: `maven:3.9-eclipse-temurin-11` oraz `eclipse-temurin:11-jre`.
    

### Link do wykonanego zadania 

https://github.com/mateuszpp/task4/actions/runs/47373760604

### 📊 Wyniki skanowania w CI/CD:

- **Trivy:**
    - Wykryto 257 podatności
    - Pakiety OS (Debian/Ubuntu): 114 podatności
    - Zależności Java : 142 podatności 
    - pebble (geobinary): 1 podatności


```
Report Summary

myapp:latest (ubuntu 26.04)

===========================

Total: 114 (UNKNOWN: 0, LOW: 12, MEDIUM: 102, HIGH: 0, CRITICAL: 0)


usr/bin/pebble (gobinary)

=========================

Total: 1 (UNKNOWN: 0, LOW: 0, MEDIUM: 1, HIGH: 0, CRITICAL: 0)


Java (jar)

==========

Total: 142 (UNKNOWN: 0, LOW: 13, MEDIUM: 52, HIGH: 55, CRITICAL: 22)
```
        
- **Semgrep (SAST):**
    - Uruchomiono reguły `p/security-audit` na plikach źródłowych Java/HTML. Natomiast nic nie znaleziono.
        

## Zadanie 4

Aplikację uruchomiono lokalnie w kontenerze (`docker run -p 8080:8080 myapp:latest`), a następnie wykonano automatyczny skan DAST narzędziem OWASP ZAP (`zap-baseline.py`).

  

### Wyniki skanowania DAST (OWASP ZAP):

Skan wygenerował raport `zap_report.html`, zawierający następujące grupy alertów:
* **High:** 0
* **Medium:** 4 (Absence of Anti-CSRF Tokens, Content Security Policy (CSP) Header Not Set, Missing Anti-clickjacking Header, Session ID in URL Rewrite)
* **Low:** 6 (Cookie without SameSite Attribute, Cross-Origin-Embedder-Policy Header Missing/Invalid, Cross-Origin-Opener-Policy Header Missing/Invalid, Cross-Origin-Resource-Policy Header Missing/Invalid, Permissions Policy Header Not Set, X-Content-Type-Options Header Missing)
* **Informational:** 3 (Modern Web Application, Session Management Response Identified, Storable and Cacheable Content)

### Podatności wykryte przez DAST, a NIEWYKRYTE przez SAST i SCA:
1. **Brak ochrony przed CSRF (Absence of Anti-CSRF Tokens — Medium, CWE-352):**
   * Wykryto brak tokenów Anti-CSRF w HTML-owych formularzach wysyłanych metodą `POST` na ścieżkach `/students/new` oraz `/students/{id}`.
2. **Brakujące nagłówki bezpieczeństwa HTTP:**
   * **Medium (CWE-693, CWE-1021):** Brak nagłówka `Content-Security-Policy` (CSP) chroniącego przed XSS oraz brak polityki `X-Frame-Options` / `frame-ancestors` zapobiegającej atakom Clickjacking.
   * **Low (CWE-693):** Brak nagłówków i polityk: `X-Content-Type-Options: nosniff` (MIME-sniffing), `Permissions-Policy`, `Cross-Origin-Embedder-Policy`, `Cross-Origin-Opener-Policy` oraz `Cross-Origin-Resource-Policy`.
3. **Niebezpieczne zarządzanie sesją:**
   * **Medium (Session ID in URL Rewrite — CWE-598):** Wykryto doklejanie identyfikatora sesji w adresie URL (`/students;jsessionid=...`), co umożliwia wyciek sesji w logach lub nagłówkach Referer.
   * **Low (Cookie without SameSite Attribute — CWE-1275):** Ciasteczko sesyjne `JSESSIONID` ustawiono bez atrybutu `SameSite`, co zwiększa podatność na ataki CSRF.
4. **Brak polityki buforowania (Storable and Cacheable Content — Informational, CWE-524):**
   * Brak instrukcji `Cache-Control` zapobiegających zapisywaniu wrażliwych odpowiedzi w pamięci podręcznej serwerów pośredniczących (proxy).

### Wyjaśnienie różnic w działaniu narzędzi (SAST vs SCA vs DAST)

* **SCA (Trivy):** Analizuje statycznie struktury plików obrazu kontenera i manifesty zależnośc.i Wykrywa znane podatności (CVE) w paczkach systemu operacyjnego oraz zewnętrznych bibliotekach (np. Spring, Tomcat, H2). Nie analizuje działania aplikacji na żywo ani nagłówków przesyłanych w protokole HTTP.
* **SAST (Semgrep):** Wykonuje statyczną analizę kodu źródłowego (white-box) pod kątem znanych wzorców błędów w kodzie autorskim. Zwrócił 0 znalezisk, ponieważ nie weryfikuje runtime'owej konfiguracji kontenera serwera aplikacyjnego (Tomcat), domyślnych zachowań frameworka w warstwie HTTP ani obecności nagłówków sieciowych.
* **DAST (OWASP ZAP):** Bada aplikację dynamicznie w trybie czarnej skrzynki (black-box), wysyłając prawdziwe żądania HTTP do działającego kontenera. Pozwala to na wykrycie błędów wynikających z konfiguracji runtime (brak tokenów CSRF w wyrenderowanym HTML, brak nagłówków bezpieczeństwa, jsessionid w URL). Nie ma jednak dostępu do kodów źródłowych ani wnętrza kontenera, dlatego nie wykryje podatności w pakietach OS czy bibliotekach JAR, które nie ujawniają się bezpośrednio w odpowiedziach HTTP.