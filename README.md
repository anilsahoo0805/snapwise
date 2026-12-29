# Snapwise

AI-powered photo management — clean, search, and remember your photo library.

Built on top of [Immich](https://immich.app) using its REST API.

## Features

- **Swipe triage** — Tinder-style swipe to delete duplicates, screenshots, burst shots, large videos
- **Cleanup dashboard** — See recoverable storage by category before you start
- **Safe deletion** — Photos go to Immich trash first, never permanently deleted without confirmation
- **Natural language search** _(coming soon)_ — "Photos of us at the beach before we moved"
- **AI memory narratives** _(coming soon)_ — Written stories from your photo albums

---

## Prerequisites

### 1. Immich Server (required)

Snapwise connects to any running Immich instance. You can self-host one locally or use an existing server.

#### Mac

```bash
mkdir ~/immich && cd ~/immich

curl -L -o docker-compose.yml \
  https://github.com/immich-app/immich/releases/latest/download/docker-compose.yml

cat > .env <<EOF
UPLOAD_LOCATION=./library
DB_DATA_LOCATION=./postgres
DB_PASSWORD=postgres
DB_USERNAME=postgres
DB_DATABASE_NAME=immich
IMMICH_VERSION=release
EOF
```

Edit `docker-compose.yml` — replace the postgres bind mount with a named volume:

```yaml
# Find this line:
- ${DB_DATA_LOCATION}:/var/lib/postgresql/data
# Replace with:
- pgdata:/var/lib/postgresql/data
```

Add `pgdata:` under the `volumes:` section at the bottom:

```yaml
volumes:
  model-cache:
  pgdata:
```

Then start:

```bash
docker compose up -d
```

#### Windows

```powershell
# 1. Enable WSL2 (PowerShell as Admin, then restart)
wsl --install

# 2. Install Docker Desktop
winget install Docker.DockerDesktop
# Open Docker Desktop → Settings → Use WSL2 engine → Apply & Restart

# 3. Create Immich folder
mkdir C:\immich
cd C:\immich

curl -L -o docker-compose.yml "https://github.com/immich-app/immich/releases/latest/download/docker-compose.yml"

@"
UPLOAD_LOCATION=./library
DB_DATA_LOCATION=./postgres
DB_PASSWORD=postgres
DB_USERNAME=postgres
DB_DATABASE_NAME=immich
IMMICH_VERSION=release
"@ | Out-File -FilePath .env -Encoding utf8
```

Apply the same postgres named volume fix as above, then:

```powershell
docker compose up -d
```

#### Verify all containers are healthy

```bash
docker ps --format "table {{.Names}}\t{{.Status}}"
```

Expected:
```
immich_server             Up X seconds (healthy)
immich_machine_learning   Up X seconds (healthy)
immich_postgres           Up X seconds (healthy)
immich_redis              Up X seconds (healthy)
```

Open Immich at `http://localhost:2283`, create your account, upload photos.

---

### 2. Immich API Key

1. Open `http://localhost:2283`
2. Click your profile photo → **Account Settings**
3. Scroll to **API Keys** → **New API Key**
4. Name it "Snapwise" → copy the key

---

### 3. Flutter SDK

#### Mac
```bash
brew install --cask flutter
```

#### Windows
```powershell
winget install Flutter.Flutter
```

Verify:
```bash
flutter doctor
```

---

## Running Snapwise

```bash
cd snapwise

# In Chrome (fastest for development)
flutter run -d chrome

# On Android device (USB connected, developer mode on)
flutter run

# On Android emulator
flutter emulators --launch <emulator-id>
flutter run
```

On the Connect screen:
- **Server URL:** `http://localhost:2283` (or your server's IP)
- **API Key:** paste the key from Immich

---

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── router.dart                  # Navigation routes
├── core/
│   ├── immich_client.dart       # Immich REST API client
│   └── secure_storage.dart      # Credentials storage
├── models/
│   ├── asset.dart               # Photo/video model
│   └── cleanup_category.dart    # Cleanup category model
├── services/
│   └── cleanup_service.dart     # Loads cleanup candidates from Immich
├── providers/
│   └── app_provider.dart        # Riverpod state providers
└── screens/
    ├── connect_screen.dart      # Server connection
    ├── dashboard_screen.dart    # Cleanup category overview
    ├── triage_screen.dart       # Swipe UI
    └── summary_screen.dart      # Session results + confirm delete
```

---

## Cleanup Categories

| Category | Detection |
|---|---|
| Duplicates | Immich `/duplicates` API |
| Burst shots | Immich `/stacks` API |
| Screenshots | Filename pattern search |
| Large videos | Size filter (>100 MB) |

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Postgres keeps restarting | Add named `pgdata:` volume (see setup above) |
| `localhost:2283` not loading | Wait 60s after `docker compose up -d` |
| Port 2283 already in use | Change `2283:2283` → `2284:2283` in docker-compose.yml |
| Connection refused in app | Make sure server URL has no trailing slash |
| Photos not loading | Check API key has read permissions in Immich |

---

## Roadmap

- [ ] Blurry / dark photo detection
- [ ] WhatsApp / meme detection
- [ ] Natural language search (LLM bridge)
- [ ] AI memory narratives
- [ ] Smart albums with rule builder
- [ ] Locked / private folder
- [ ] Year in review
- [ ] Cloud SaaS hosting option
