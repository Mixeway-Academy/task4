# Zad1
Wynik z konsoli po uruchomieniu przez docer:

# Zad2
Wynik z konsoli po uruchomieniu przez docer:

# Zad3
Mój plik `security-scan.yml`:
``` ymlname: Security Scan'

on:
  push:
    branches: ["main"]
  pull_request:
    branches: ["main"]

jobs:
  security-tests:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Build Docker image
        run: docker build -t myapp:latest .

      - name: Install Trivy
        run: |
          sudo apt-get update
          sudo apt-get install -y apt-transport-https gnupg lsb-release
          wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | sudo apt-key add -
          echo "deb https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | sudo tee /etc/apt/sources.list.d/trivy.list
          sudo apt-get update
          sudo apt-get install -y trivy

      - name: Run Trivy scan
        run: trivy image myapp:latest

      - name: Install Semgrep
        run: |
          python3 -m pip install --upgrade pip
          pip install semgrep

      - name: Run Semgrep SAST
        run: semgrep --config p/security-audit .

```
Wynik w Github (link do akcji: https://github.com/KarolZebala/kz-tbo-task4/actions/runs/20188961555/job/57963578095):


# Zad 4

