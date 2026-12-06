# Ćwieczenie nr 4 - TBO 
## Franciszek Makulski
## Zadanie 1 - Trivy na lokalnie zbudowanym obrazie Dockera
Na początku dokonałem zmiany w pliku `dockerfile` - obrazy openjdk:11-jdk-slim oraz maven:3.8.3-openjdk-11-slim zastąpiłem przez eclipse-temurin:11-jre / maven:3.9-eclipse-temurin-11 by umożliwić budowanie na VM. Skanowanie zwróciło raport o wykrytych podatnościach, ich krytyczności i informacji, czy zostały już naprawione:

<img width="459" height="194" alt="image" src="https://github.com/user-attachments/assets/256d4713-4501-4ae7-8a80-9c89d77647dd" />

Test zadziałał poprawnie. Przykłady podatności znalezionych w JDK (określanych jako krytyczne i poważne):

<img width="1069" height="662" alt="image" src="https://github.com/user-attachments/assets/f0f05cd4-7706-4d4f-bffb-7863678bd1e3" />

## Zadanie 2 - SAST z wykorzystaniem Semgrep
Użycie narzędzia `Semgrep` umożliwiło statyczną analizę kodu — uruchomiono 445 reguł na 1776 plikach śledzonych przez Git, wykrywając łącznie 13 podatności o statusie *blocking*. W kodzie źródłowym samej aplikacji w języku Java nie znaleziono żadnych błędów, natomiast w głównym pliku `Dockerfile` wskazano brak dyrektywy `USER`, przez co kontener uruchamia się z uprawnieniami `root`. Pozostałe 12 zgłoszeń dotyczy zewnętrznych bibliotek w katalogu `vendors` (Bootstrap oraz jQuery Mask) i obejmuje głównie ryzyko ataku ReDoS (dynamiczne `RegExp`), brak użytkownika non-root oraz użycie `sudo` w pomocniczym `Dockerfile`, a także potencjalnie niebezpieczne wywołanie powłoki w pliku `deploy.rb`.

<img width="386" height="202" alt="image" src="https://github.com/user-attachments/assets/4b60ac7e-4d24-464e-b8bf-1b2f651ba116" />

<img width="566" height="190" alt="image" src="https://github.com/user-attachments/assets/b5d9d4a5-805f-402b-a234-e02ff151e1d7" />

## Zadanie 3 - Przygotowanie procesu CI/CD

Utworzyłem specjalny plik `.github/workflows/security-scan.yml` w którym opisałem kolejne etapy pipeline'u. Wszystkie kroki przebiegły poprawnie. Kolejno: 
- zbudowano obrazy, 
- skanowanie Trivy zidentyfikowało 114 podatności w warstwie systemu (ubuntu 26.04), 142 w zależnościach aplikacji (app.jar) oraz 1 w usr/bin/pebble
- skanowanie Semrep nie wyrzuciło błędów, ponieważ użyto mniejszego zestawu reguł niż w zadaniu 2. 

![screen wyniku workflow](workflow.png)

Pozytywne wyniki workflow znajdują się na powyższym screenie, a szczegółowo można się z nimi zapoznać pod linkiem: [Link do zadania w CI/CD](https://github.com/frandalf15/TBO-task4/actions/runs/47340422636/job/145066510989).

## Zadanie 4 - Uruchomienie aplikacji lokalnie + DAST z wykorzystaniem ZAP
Aplikację uruchomiono lokalnie w kontenerze Docker (`myapp:latest` na porcie `8080`) i przeskanowano narzędziem OWASP ZAP (`zap-baseline.py`).
W wyniku skanowania otrzymano logi: 

`FAIL-NEW: 0     FAIL-INPROG: 0  WARN-NEW: 11    WARN-INPROG: 0  INFO: 0 IGNORE: 0       PASS: 57`

oraz raport w formacie .html:


![ZAP statystyki](image.png)
![ZAP wyniki](zap.png)

## Wyniki skanowania DAST (OWASP ZAP)
 Skanowanie zakończyło się bez błędów krytycznych (`FAIL-NEW: 0`, `PASS: 57`), jednak wykazało **13 typów alertów** w raporcie HTML:
* **Medium (4):** brak tokenów Anti-CSRF w formularzach (`/students/new`, edycja studenta), brak nagłówka `Content-Security-Policy (CSP)`, brak nagłówka przeciw clickjackingowi (`X-Frame-Options` / `frame-ancestors`), przekazywanie identyfikatora sesji w adresie URL (`Session ID in URL Rewrite` – `jsessionid`).
* **Low (6):** brak atrybutu `SameSite` w ciasteczku sesyjnym, brak nagłówków `X-Content-Type-Options`, `Permissions-Policy` oraz nagłówków izolacji Cross-Origin (`COEP`, `COOP`, `CORP`).
* **Informational (3):** wykrycie nowoczesnej aplikacji webowej, identyfikacja zarządzania sesją oraz możliwość buforowania (cache) odpowiedzi.

## Porównanie wyników: DAST (ZAP) vs SAST (Semgrep) vs SCA (Trivy)

| Metoda i narzędzie | Co wykryto w tym projekcie | Czego nie wykryto |
| :--- | :--- | :--- |
| **SCA (Trivy)** | Znane podatności CVE w obrazie i zależnościach (`114` w systemie Ubuntu, `142` w `app.jar`, `1` w `pebble`). | Błędów w kodzie własnym oraz braków w konfiguracji serwera HTTP i sesji. |
| **SAST (Semgrep)** | Problemy w plikach statycznych: brak `USER` w `Dockerfile`, potencjalny ReDoS (`RegExp`) i błędy w katalogu `vendors` (lokalnie 13 zgłoszeń; w CI dla `p/security-audit` 0 zgłoszeń). | Podatności widocznych dopiero po uruchomieniu serwera (brakujące nagłówki HTTP, brak Anti-CSRF, `jsessionid` w URL, flagi cookie). |
| **DAST (OWASP ZAP)** | Błędy konfiguracji odpowiedzi HTTP (brak CSP, X-Frame-Options, X-Content-Type-Options), luki w sesji (`jsessionid` w URL, brak `SameSite`) oraz brak ochrony Anti-CSRF. | Podatnych wersji bibliotek w `app.jar` i systemie bazowym oraz błędów w `Dockerfile`. |

## Dlaczego występują różnice w wynikach?
Różnice wynikają z zupełnie innego sposobu działania i punktu widzenia narzędzi:
1. **Analiza statyczna vs uruchomiona aplikacja (runtime):** SCA (Trivy) sprawdza wyłącznie wersje pakietów i bibliotek w bazach CVE, a SAST (Semgrep) analizuje kod źródłowy bez jego uruchamiania. DAST (OWASP ZAP) działa w modelu *black-box* – wysyła realne żądania HTTP do działającego kontenera i analizuje faktyczne odpowiedzi serwera.
2. **Domyślna konfiguracja środowiska uruchomieniowego:** Brak nagłówków bezpieczeństwa HTTP, brak atrybutu `SameSite` czy dopisywanie `jsessionid` do URL wynikają z domyślnego zachowania serwera aplikacyjnego (Spring Boot / Tomcat) oraz braku włączonego modułu Spring Security. Ponieważ nie są to jawne błędy zapisane w linii kodu, skanery statyczne (Semgrep) i zależności (Trivy) nie są w stanie ich wychwycić.

**Podsumowując:** Narzędzia SCA, SAST i DAST wzajemnie się uzupełniają — dopiero ich połączenie w procesie CI/CD pozwala wykryć zarówno podatne komponenty, błędy w kodzie/konfiguracji kontenera, jak i luki w działającej aplikacji webowej.
