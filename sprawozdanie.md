# Zad1  
Obraz:  
![img.png](.github/task4-1.png)

Podsumowanie skanu z Trivy:  
![img.png](.github/task4-2.png) 
![img.png](.github/task4-3.png)
![img.png](.github/task4-4.png)

# Zad2  
![img.png](.github/task4-5.png)  
![img.png](.github/task4-6.png) 
![img.png](.github/task4-7.png)

# Zadanie 3  
CI/CD działa. Poniżej widać wyniki działania obu skanerów, zgodne z lokalnymi skanami.

Musiałem zmienić dockerfile - obrazu jaki podany był w instrukcji nie ma dostępnego w repo.  
![img.png](.github/task4-8.png)

![img.png](.github/task4-9.png)  
![img.png](.github/task4-10.png)

Link do job-a w zadaniu 3
[tutaj](https://github.com/franciszekfabisiak/task4/actions/runs/46695314848/job/142813550379)

Konfiguracja do zadania dostępna w .github/workflows/security-scan.yml
# Zadanie 4  
![img.png](.github/task4-11.png)
![img.png](.github/task4-12.png)

### **Porównanie wyników DAST, SAST i SCA**

Podczas analizy bezpieczeństwa wykorzystano trzy narzędzia: Semgrep (SAST), Trivy (SCA i skanowanie obrazu kontenerowego) oraz OWASP ZAP (DAST).

OWASP ZAP wykrył następujące problemy:

* **Content-Type Header Missing (10019)** – brak nagłówka określającego typ zawartości odpowiedzi HTTP.  
* **Content Security Policy Header Not Set (10038)** – brak polityki CSP ograniczającej źródła, z których przeglądarka może ładować zasoby.  
* **Storable but Non-Cacheable Content (10049)** – nieodpowiednia konfiguracja przechowywania odpowiedzi w pamięci podręcznej.  
* **Permissions Policy Header Not Set (10063)** – brak nagłówka ograniczającego dostęp do wybranych funkcji przeglądarki.

Są to problemy związane przede wszystkim z konfiguracją i zachowaniem aplikacji podczas komunikacji HTTP.

Problemy te mogą nie zostać wykryte przez Semgrep ani Trivy, ponieważ:

* Semgrep analizuje kod źródłowy i szuka potencjalnie niebezpiecznych fragmentów kodu.  
* Trivy sprawdza znane podatności w zależnościach i komponentach obrazu kontenerowego.  
* OWASP ZAP analizuje rzeczywiste odpowiedzi uruchomionej aplikacji i może wykrywać problemy widoczne dopiero podczas jej działania.

Różnice w wynikach wynikają z odmiennego sposobu działania tych narzędzi. Uzupełniają się one wzajemnie, zapewniając szerszą analizę bezpieczeństwa aplikacji.

W przeprowadzonym skanowaniu ZAP wykrył 4 rodzaje ostrzeżeń (WARN), 64 testy zakończyły się powodzeniem (PASS), a liczba problemów FAIL wyniosła 0.



