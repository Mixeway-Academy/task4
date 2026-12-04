## Zad 1

Raport SCA wygenerowany przez narzędzie Trivy zidentyfikował łącznie 257 znanych podatności (CVE) w trzech przeskanowanych celach obrazu kontenera oraz brak wykrytych sekretów. Wszystkie luki o krytycznym i wysokim stopniu zagrożenia skumulowane są wyłącznie w archiwum aplikacji Javy (app.jar), podczas gdy warstwa systemu operacyjnego oraz binarka Go zawierają wyłącznie błędy o niskim i średnim ryzyku. Cały raport znajduje się w pliku: `sca_trivy_report.txt`.

## Zad 2

Analiza statyczna kodu (SAST) przeprowadzona narzędziem Semgrep na 1777 plikach śledzonych przez system Git wykazała 13 znalezisk, z których wszystkie mają status blokujący (Blocking). Żaden z wykrytych problemów nie dotyczy kodu backendowego — jedno znalezisko pochodzi z głównego pliku Dockerfile, natomiast pozostałe 12 zlokalizowano w katalogu zewnętrznych bibliotek frontendowych src/main/resources/static/vendors/. Cały raport znajduje się w pliku: `sast_semgrep_report.txt`.

## Zad 3

Link do zadania: https://github.com/e66e/task4/actions/runs/47348245619. Pierwsze zadnie (https://github.com/e66e/task4/actions/runs/47346901265) nie powiodło się z powodu konfliktu między pip a systemowymi pakietami Ubuntu. Semgrep wymaga biblioteki typing-extensions w wersji 4.16.0, podczas gdy na maszynie GitHub Actions jest już zainstalowana wersja 4.15.0 dostarczona przez menedżer pakietów systemu (apt). Ponieważ nie została ona zainstalowana przez pip, program nie może jej odinstalować ani nadpisać.

## Zad 4

Żadna z podatności ani obserwacji wykazanych w raporcie DAST nie została wykryta w skanach SCA ani SAST. Semgrep zidentyfikował wyłącznie błędy konfiguracji w plikach Dockerfile, potencjalne podatności ReDoS w statycznych bibliotekach frontendowych (bootstrap, fontawesome, jquery-mask) oraz niebezpieczne wywołanie powłoki w deploy.rb. Z kolei Trivy wykrył łącznie 257 znanych podatności (CVE) w pakietach systemu Ubuntu 26.04, bibliotekach archiwum app.jar oraz binarce usr/bin/pebble, nie analizując jednak zachowania działającej aplikacji.

Różnice w wynikach wynikają zarówno z odmiennej natury samych metodologii testowania, jak i ze specyfiki badanego stosu technologicznego (aplikacja Spring Boot 2.5.3 z wbudowanym serwerem Apache Tomcat 9.0.50 i szablonami Thymeleaf 3.0.12).

**SCA (Trivy)** działa wyłącznie na poziomie metadanych komponentów i binariów – porównuje wersje pakietów systemu operacyjnego oraz zależności w pliku app.jar z bazami znanych podatności (CVE).

**SAST (Semgrep)** analizuje statyczny kod źródłowy w repozytorium poprzez dopasowywanie reguł do drzewa składniowego (AST).

**DAST (OWASP ZAP)** testuje działającą aplikację jako „czarną skrzynkę” (black-box) przez protokół HTTP. Ocenia rzeczywisty efekt współpracy całego środowiska uruchomieniowego: kodu aplikacji, frameworka, kontenera serwletów oraz konfiguracji serwera.

Skaner OWASP ZAP przebadał uruchomioną aplikację, identyfikując 4 alerty średniego ryzyka, 6 niskiego ryzyka oraz 4 wpisy informacyjne.

### Średni poziom ryzyka

- Absence of Anti-CSRF Tokens (CWE-352) – brak tokenów chroniących przed atakami Cross-Site Request Forgery w formularzach HTML wysyłających dane metodą POST (wykryto 2 wystąpienia: na stronach /students/new oraz /students/068e07e3-533e-42f8-85ff-49381d16353b).
- Content Security Policy (CSP) Header Not Set (CWE-693) – brak nagłówka HTTP Content-Security-Policy w odpowiedziach serwera (problem systemowy). Nagłówek CSP pozwala zdefiniować zaufane źródła dla skryptów, stylów, ramek i multimediów; jego brak pozbawia przeglądarkę istotnej warstwy ochrony ograniczającej skutki ewentualnych ataków XSS oraz wstrzykiwania nieautoryzowanych zasobów.
- Missing Anti-clickjacking Header (CWE-1021) – brak nagłówka X-Frame-Options lub dyrektywy frame-ancestors w polityce CSP (problem systemowy). Umożliwia to osadzenie widoków aplikacji wewnątrz elementu `<iframe>` na zewnętrznej witrynie i przeprowadzenie ataku typu Clickjacking (przechwycenie kliknięć użytkownika przez nałożenie niewidocznej warstwy interfejsu).
- Session ID in URL Rewrite (CWE-598) – przekazywanie identyfikatora sesji bezpośrednio w adresie URL (/students;jsessionid=3E7155CD38A0EFC9E8ADB8C074AA6C4F). Identyfikator sesji zawarty w ścieżce URL może wyciec w nagłówku Referer przy przejściu na zewnętrzne odnośniki, a ponadto zapisuje się w historii przeglądarki, logach serwerów proxy oraz logach dostępowych serwera, co zwiększa ryzyko przejęcia sesji (Session Hijacking).

### Niski poziom ryzyka

- Cookie without SameSite Attribute (CWE-1275)
- Brak lub nieprawidłowe nagłówki izolacji międzyźródłowej (CWE-693)
- Permissions Policy Header Not Set (CWE-693)
- X-Content-Type-Options Header Missing (CWE-693)
