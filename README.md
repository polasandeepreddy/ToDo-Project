# Django Todo Application

A full-featured todo application built with Django, PostgreSQL (Supabase), and Docker support for Google Cloud deployment.

## Features

- User authentication (register, login, logout)
- Create, read, update, and delete todos
- Mark todos as complete/incomplete
- User-specific todo lists
- Responsive design
- PostgreSQL database with Supabase integration
- Docker containerization
- Google Cloud deployment ready

## Tech Stack

- **Backend**: Django 4.2
- **Database**: PostgreSQL (Supabase)
- **Server**: Gunicorn
- **Containerization**: Docker
- **Cloud Platform**: Google Cloud Platform

## Prerequisites

- Python 3.11+
- Docker and Docker Compose
- Google Cloud SDK (for deployment)
- Supabase account

## Local Development Setup

### 1. Clone and Setup Environment

```bash
cp .env.example .env
```

Edit `.env` and add your Supabase credentials:
- `DB_PASSWORD`: Your Supabase database password
- `DJANGO_SECRET_KEY`: Generate a secure key

### 2. Install Dependencies

```bash
pip install -r requirements.txt
```

### 3. Run Migrations

```bash
python manage.py migrate
python manage.py createsuperuser
```

### 4. Run Development Server

```bash
python manage.py runserver
```

Visit `http://localhost:8000`

## Docker Deployment

### Local Docker Setup

```bash
docker-compose up --build
```

The application will be available at `http://localhost:8000`

### Build Docker Image

```bash
docker build -t django-todo-app .
```

## Google Cloud Deployment

### 1. Setup Google Cloud Project

```bash
gcloud init
gcloud config set project YOUR_PROJECT_ID
```

### 2. Deploy to Google App Engine

```bash
gcloud app deploy
```

### 3. Configure Database

Update `app.yaml` with your Supabase database credentials as environment variables:

```yaml
env_variables:
  DB_NAME: "postgres"
  DB_USER: "postgres"
  DB_PASSWORD: "your_password"
  DB_HOST: "db.your-project.supabase.co"
  DB_PORT: "6543"
```

### 4. Run Migrations on Cloud

```bash
gcloud app deploy
gcloud app browse
```

## Google Cloud Run Deployment (Alternative)

### 1. Build and Push to Container Registry

```bash
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/django-todo

gcloud run deploy django-todo \
  --image gcr.io/YOUR_PROJECT_ID/django-todo \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

### 2. Set Environment Variables

```bash
gcloud run services update django-todo \
  --set-env-vars DB_NAME=postgres,DB_USER=postgres,DB_PASSWORD=your_password,DB_HOST=db.your-project.supabase.co,DB_PORT=6543
```

## Project Structure

```
.
├── todoproject/          # Django project settings
│   ├── settings.py       # Project configuration
│   ├── urls.py           # URL routing
│   └── wsgi.py           # WSGI application
├── todos/                # Todo app
│   ├── models.py         # Database models
│   ├── views.py          # View functions
│   ├── forms.py          # Django forms
│   ├── urls.py           # App URLs
│   └── admin.py          # Admin configuration
├── templates/            # HTML templates
│   ├── base.html         # Base template
│   └── todos/            # Todo templates
├── Dockerfile            # Docker configuration
├── docker-compose.yml    # Docker Compose setup
├── app.yaml              # Google App Engine config
├── requirements.txt      # Python dependencies
└── manage.py             # Django management script
```

## Database Models

### Todo Model
- `user`: Foreign key to User
- `title`: Todo title (max 200 chars)
- `description`: Optional description
- `completed`: Boolean status
- `created_at`: Timestamp
- `updated_at`: Timestamp

## API Endpoints

- `/` - Todo list (requires login)
- `/register/` - User registration
- `/login/` - User login
- `/logout/` - User logout
- `/create/` - Create new todo
- `/update/<id>/` - Update todo
- `/delete/<id>/` - Delete todo
- `/toggle/<id>/` - Toggle todo status
- `/admin/` - Django admin panel

## Environment Variables

Required environment variables:

```
DB_NAME=postgres
DB_USER=postgres
DB_PASSWORD=your_password
DB_HOST=db.your-project.supabase.co
DB_PORT=6543

DJANGO_SECRET_KEY=your-secret-key
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1,your-domain.com
```

## Security Notes

- Change `DJANGO_SECRET_KEY` in production
- Set `DEBUG=False` in production
- Update `ALLOWED_HOSTS` with your domain
- Use strong database passwords
- Enable HTTPS in production

## Troubleshooting

### Database Connection Issues
- Verify Supabase credentials in `.env`
- Check if database port is correct (usually 6543 for Supabase)
- Ensure Supabase project is running

### Docker Issues
- Make sure ports 8000 and 5432 are not in use
- Run `docker-compose down -v` to reset volumes

### Google Cloud Deployment Issues
- Verify project ID is correct
- Check billing is enabled
- Review logs: `gcloud app logs tail -s default`

## License

MIT License
# ToDo-Project
