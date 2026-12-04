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

