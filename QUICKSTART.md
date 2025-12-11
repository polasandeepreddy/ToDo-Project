# Quick Start Guide

Get your Django Todo app running in minutes!

## Prerequisites

- Python 3.11+
- Docker (optional)
- Supabase account

## 1. Setup Environment

```bash
cp .env.example .env
```

Edit `.env` and add:
- Your Supabase database password
- Generate a Django secret key

Generate secret key:
```bash
python -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())'
```

## 2. Run Setup Script

```bash
chmod +x setup.sh
./setup.sh
```

Or manually:

```bash
pip install -r requirements.txt
python manage.py migrate
python manage.py collectstatic --noinput
python manage.py createsuperuser
```

## 3. Run Application

### Development Server
```bash
python manage.py runserver
```

Visit: http://localhost:8000

### Docker
```bash
docker-compose up --build
```

Visit: http://localhost:8000

## 4. Create Your First Todo

1. Register a new account at `/register/`
2. Login at `/login/`
3. Create your first todo!

## Deploy to Google Cloud

### Quick Deploy to App Engine
```bash
gcloud app deploy
```

### Quick Deploy to Cloud Run
```bash
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/django-todo
gcloud run deploy django-todo --image gcr.io/YOUR_PROJECT_ID/django-todo --platform managed --region us-central1 --allow-unauthenticated
```

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions.

## Troubleshooting

**Database connection failed**
- Check Supabase credentials in `.env`
- Verify port is 6543 (Supabase default)

**Static files not loading**
- Run `python manage.py collectstatic`

**Docker issues**
- Ensure ports 8000 and 5432 are free
- Run `docker-compose down -v` to reset

## What's Next?

- Customize the design in `templates/`
- Add more features to `todos/views.py`
- Deploy to Google Cloud
- Set up custom domain

## Key Files

- `todoproject/settings.py` - Configuration
- `todos/models.py` - Database models
- `todos/views.py` - Application logic
- `templates/` - HTML templates
- `Dockerfile` - Container definition
- `app.yaml` - Google App Engine config

## Support

Check out:
- [README.md](README.md) - Full documentation
- [DEPLOYMENT.md](DEPLOYMENT.md) - Deployment guide
- Django docs: https://docs.djangoproject.com
