# recon-toolbox

A self-contained Docker environment with recon and offensive security tools.
Run scans without installing anything on your host — the container spins up
on demand, runs the task, and removes itself when done.

**Tools included:** nmap, ffuf, nuclei, subfinder, assetfinder, httpx, dnsx,
gobuster, katana, waybackurls, anew, plus the full SecLists wordlist
collection at `/opt/SecLists`.

## Layout

```
recon-toolbox/
├── Dockerfile
├── docker-compose.yml
├── requirements.txt
├── .env                # API keys (copy from .env.example, gitignored)
├── build.sh            # build the image (one-time / after changes)
└── recon.sh            # ./recon.sh <domain>
```

## First time

```bash
cp .env.example .env       # add API keys (or leave blank)
chmod +x build.sh recon.sh
./build.sh                 # builds image (~5-10 min first time)
```

## Usage

Run the built-in recon pipeline (subfinder → assetfinder → dnsx → httpx):

```bash
./recon.sh example.com
./recon.sh example.com | tee out.txt    # save output to file
```

Or run any tool directly, no script needed:

```bash
docker compose run --rm app nmap -sV target.com
docker compose run --rm app subfinder -d example.com
docker compose run --rm app nuclei -u https://target.com -severity high,critical
```

For longer sessions, drop into an interactive shell:

```bash
docker compose run --rm app bash
```

Container starts, runs the task, removes itself. Nothing left in the background.

## Adding more recon tasks

Make another script next to `recon.sh` (e.g. `portscan.sh`) using the same
`docker compose run --rm app bash -c "..."` pattern.

## Rebuilding

After editing the Dockerfile or `requirements.txt`:

```bash
./build.sh
```

To force-refresh tools and SecLists to their latest versions:

```bash
docker compose build --no-cache
```

## Disclaimer

Use only against systems you own or have explicit permission to test.