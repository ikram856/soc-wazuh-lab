# 🛡️ Laboratoire SOC : détection et réponse automatique avec Wazuh

> Un centre opérationnel de sécurité (SOC) virtualisé, basé sur **Wazuh 4.9.2**. Il détecte 5 scénarios d'attaque réels, les rattache au référentiel **MITRE ATT&CK** et bloque automatiquement l'attaquant grâce à l'**Active Response**.

![Wazuh](https://img.shields.io/badge/Wazuh-4.9.2-blue?style=flat-square)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%20%7C%2024.04-E95420?style=flat-square&logo=ubuntu&logoColor=white)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-Mapped-red?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

🇬🇧 [English version](README.md)

---

## 🎓 Contexte

Projet de fin d'année (**PFA**) du cycle ingénieur de la **FST Marrakech**, filière **Sécurité IT (SIT)**. Il a été réalisé en 2026 lors d'un stage au **Groupe OCP, complexe industriel de Jorf Lasfar (JFC)**.

**Problématique :** les événements de sécurité sont dispersés sur les machines, donc les attaques passent inaperçues. **Objectif :** centraliser, corréler et répondre avec une solution SIEM/XDR open source et gratuite.

**Encadrants :** M'hammed Imelloul, Mohammed Selmani Bouayoune (Groupe OCP)

## ✅ Ce que montre ce laboratoire

- Le déploiement complet de Wazuh (manager, indexer, dashboard) et l'enrôlement des agents
- L'écriture et le débogage de **règles de détection personnalisées** (scans Nmap via les journaux iptables)
- La **surveillance d'intégrité des fichiers (FIM)** en temps réel, enrichie par **auditd (whodata)**
- La correspondance de chaque alerte avec **MITRE ATT&CK**
- La **réponse automatique** : l'IP de l'attaquant est bloquée environ 2 s après la détection

## 🧪 Architecture

```mermaid
flowchart TB
  subgraph LAB["Réseau Host-only · 192.168.56.0/24"]
    K["🐉 Kali Linux<br/>Attaquant<br/>192.168.56.12"]
    A["🐧 Agent Ubuntu 24.04<br/>Cible<br/>192.168.56.11"]
    subgraph S["Serveur Wazuh · Ubuntu Server 22.04 · 192.168.56.10"]
      M["Manager"] --> I["Indexer"] --> D["Dashboard"]
    end
  end
  K -- "brute force SSH, scan de ports" --> A
  A -- "événements (1514/tcp)" --> M
  M -. "Active Response : firewall-drop" .-> A
```

| Machine | Rôle | IP | Ressources |
|---------|------|----|-----------|
| Ubuntu Server 22.04 LTS | Serveur Wazuh (manager, indexer, dashboard) | 192.168.56.10 | 4 vCPU · 6 Go RAM · 30 Go |
| Ubuntu 24.04.3 LTS | Cible Linux surveillée (agent `002`) | 192.168.56.11 | 2 vCPU · 2 Go RAM |
| Kali Linux | Attaquant (Hydra, Nmap, Netcat) | 192.168.56.12 | 2 vCPU · 4 Go RAM |
| Windows 10 *(optionnel)* | Agent Windows, non utilisé dans les 5 scénarios | 192.168.56.13 | — |

## 🗂️ Organisation du dépôt

| Dossier / fichier | Contenu |
|-------------------|---------|
| [`rules/local_rules.xml`](rules/local_rules.xml) | Règles personnalisées de détection Nmap (100099 à 100102) |
| [`configs/manager/`](configs/manager/) | Configuration de l'Active Response (firewall-drop) |
| [`configs/agent/`](configs/agent/) | FIM (Syscheck realtime et whodata) et règles auditd |
| [`configs/iptables-rules.sh`](configs/iptables-rules.sh) | Règle iptables de journalisation des scans |
| [`docs/installation.md`](docs/installation.md) | Installation pas à pas et dépannage |
| [`docs/scenarios/`](docs/scenarios/) | Une page par scénario : commandes, alertes, analyse |
| [`docs/rules-reference.md`](docs/rules-reference.md) | Toutes les règles déclenchées, avec niveau et technique MITRE |
| [`screenshots/`](screenshots/) | Captures de preuve, un dossier par scénario |

## 🔍 Scénarios

| # | Scénario | Action | Règles clés | MITRE | Détails |
|:-:|----------|--------|-------------|-------|---------|
| 1 | Brute force SSH | Hydra | 5760, 5503, 5715 | T1110, T1078 | [→](docs/scenarios/01-ssh-bruteforce.md) |
| 2 | Scan de ports | `nmap -sS` / `-sU` | **100100**, **100101** (niveau 15) | T1046 | [→](docs/scenarios/02-nmap-portscan.md) |
| 3 | Intégrité des fichiers (FIM) | création, modification, suppression | 554, 550, 553 | T1565, T1070.004 | [→](docs/scenarios/03-fim.md) |
| 4 | Création d'un utilisateur | `sudo adduser` | **5902**, 5904, 5402 | T1136 | [→](docs/scenarios/04-user-creation.md) |
| 5 | Active Response | brute force puis blocage automatique | 5763 puis **651** | T1110 | [→](docs/scenarios/05-active-response.md) |

## 📊 Résultats

| Scénario | Date (2026) | Alertes | Rapidité mesurée |
|----------|-------------|---------|------------------|
| Brute force SSH | 14 juillet | 10 échecs + 1 succès | 10 alertes en **2 s environ** |
| Scan Nmap | 28 juillet | **146** (140 TCP + 6 UDP) | dès le début du scan, sur environ 2 min |
| FIM | 31 juillet | 3 opérations détectées, 23 alertes FIM au total | détection **immédiate** (temps réel) |
| Création d'utilisateur | 2 août | 11 (5 règles distinctes) | dans la même seconde que `adduser` |
| Active Response | 17 août | 651 (blocage) + 652 (déblocage après 600 s) | **2,1 s** entre la détection et le blocage |

## 🧭 Limites et perspectives

- Le laboratoire est petit et isolé, donc les résultats ne valent pas pour un parc de plusieurs milliers de machines.
- Les règles Nmap génèrent une alerte par paquet. Il faudrait une corrélation par fréquence (`frequency`/`timeframe`).
- L'Active Response peut bloquer des utilisateurs légitimes : il faut régler les seuils et une liste blanche.
- **Pistes :** agent Windows avec Sysmon, Suricata (NIDS), alertes par e-mail ou Slack, SOAR (Shuffle), modules Vulnerability Detection et SCA.

## ⚠️ Avertissement

Ce dépôt est à usage **pédagogique**, uniquement dans un laboratoire isolé. Aucun identifiant, clé d'agent ou certificat n'y est publié.

## 👩‍💻 Auteure

**Ikram Ezziouani**, élève ingénieure en Sécurité IT (SIT) à la FST Marrakech

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/ikram-ezziouani-b7737b25b/)
[![GitHub](https://img.shields.io/badge/GitHub-100000?style=flat-square&logo=github&logoColor=white)](https://github.com/ikram856)

Licence : [MIT](LICENSE)
