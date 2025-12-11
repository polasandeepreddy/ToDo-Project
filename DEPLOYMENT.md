# Deployment Guide for Google Cloud

This guide will walk you through deploying your Django Todo application to Google Cloud Platform.

## Deployment Options

You have two main options for deploying to Google Cloud:

1. **Google App Engine** - Fully managed platform (recommended for beginners)
2. **Google Cloud Run** - Container-based serverless platform (more flexibility)

## Prerequisites

1. A Google Cloud account with billing enabled
2. Google Cloud SDK installed locally
3. Supabase database configured and running
4. Docker installed (for Cloud Run deployment)

## Option 1: Google App Engine Deployment

### Step 1: Install Google Cloud SDK

Download and install from: https://cloud.google.com/sdk/docs/install

### Step 2: Initialize Google Cloud

```bash
gcloud init
```

Follow the prompts to:
- Log in to your Google account
- Select or create a new project
- Choose a default region

### Step 3: Enable Required Services

```bash
gcloud services enable appengine.googleapis.com
gcloud services enable cloudbuild.googleapis.com
```

### Step 4: Configure Environment Variables

Update the `app.yaml` file with your actual credentials:

```yaml
env_variables:
  DB_NAME: "postgres"
  DB_USER: "postgres"
  DB_PASSWORD: "your_actual_supabase_password"
  DB_HOST: "db.your-project.supabase.co"
  DB_PORT: "6543"
  DJANGO_SECRET_KEY: "generate-a-secure-key-here"
  DEBUG: "False"
  ALLOWED_HOSTS: "your-app-id.appspot.com"
```

To generate a secure Django secret key:

```bash
python -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())'
```

### Step 5: Collect Static Files

```bash
python manage.py collectstatic --noinput
```

### Step 6: Deploy

```bash
gcloud app deploy
```

This will:
- Upload your code
- Build the application
- Deploy to App Engine

### Step 7: Run Database Migrations

After deployment, you need to run migrations. You can do this by:

1. Using Cloud Shell:
```bash
gcloud app browse
gcloud cloud-shell ssh
cd your-app-directory
python manage.py migrate
python manage.py createsuperuser
```

2. Or locally with direct database connection

### Step 8: View Your Application

```bash
gcloud app browse
```

Or visit: https://YOUR_PROJECT_ID.appspot.com

## Option 2: Google Cloud Run Deployment

### Step 1: Set Up Project

```bash
gcloud config set project YOUR_PROJECT_ID
```

### Step 2: Enable Required APIs

```bash
gcloud services enable run.googleapis.com
gcloud services enable cloudbuild.googleapis.com
gcloud services enable containerregistry.googleapis.com
```

### Step 3: Build Container Image

```bash
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/django-todo
```

This command:
- Builds your Docker image
- Pushes it to Google Container Registry

### Step 4: Deploy to Cloud Run

```bash
gcloud run deploy django-todo \
  --image gcr.io/YOUR_PROJECT_ID/django-todo \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --port 8080 \
  --memory 512Mi \
  --timeout 300
```

### Step 5: Set Environment Variables

```bash
gcloud run services update django-todo \
  --set-env-vars \
  DB_NAME=postgres,\
  DB_USER=postgres,\
  DB_PASSWORD=your_password,\
  DB_HOST=db.your-project.supabase.co,\
  DB_PORT=6543,\
  DJANGO_SECRET_KEY=your-secret-key,\
  DEBUG=False
```

### Step 6: Get Service URL

```bash
gcloud run services describe django-todo --region us-central1 --format 'value(status.url)'
```

### Step 7: Update Allowed Hosts

Update the environment variable with your Cloud Run URL:

```bash
gcloud run services update django-todo \
  --update-env-vars ALLOWED_HOSTS=your-service-url.run.app
```

### Step 8: Run Migrations

You can run migrations using Cloud Run Jobs or by connecting to your database directly:

```bash
gcloud run jobs create django-migrate \
  --image gcr.io/YOUR_PROJECT_ID/django-todo \
  --region us-central1 \
  --set-env-vars [same as above] \
  --command python,manage.py,migrate

gcloud run jobs execute django-migrate
```

## Continuous Deployment with Cloud Build

Create a `cloudbuild.yaml` file for automated deployments:

```yaml
steps:
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/django-todo', '.']

  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/django-todo']

  - name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
    entrypoint: gcloud
    args:
      - 'run'
      - 'deploy'
      - 'django-todo'
      - '--image'
      - 'gcr.io/$PROJECT_ID/django-todo'
      - '--region'
      - 'us-central1'
      - '--platform'
      - 'managed'

images:
  - 'gcr.io/$PROJECT_ID/django-todo'
```

## Database Setup

### Connect to Supabase

Your Django application is configured to use Supabase PostgreSQL. Make sure:

1. Your Supabase project is created
2. You have the database credentials
3. The connection string format is correct:
   - Host: `db.your-project.supabase.co`
   - Port: `6543` (Supabase uses port 6543 for direct connections)
   - Database: `postgres`

### Run Migrations

After deployment, run:

```bash
python manage.py migrate
python manage.py createsuperuser
```

## Monitoring and Logs

### View Logs (App Engine)

```bash
gcloud app logs tail -s default
```

### View Logs (Cloud Run)

```bash
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=django-todo" --limit 50 --format json
```

Or use the Google Cloud Console: Cloud Run > Your Service > Logs

## Cost Optimization

### App Engine
- Uses instance hours billing
- Free tier: 28 instance hours per day
- Scales automatically

### Cloud Run
- Pay per request
- Free tier: 2 million requests per month
- Better for low-traffic applications

## Security Checklist

- [ ] Set `DEBUG=False` in production
- [ ] Use a strong `DJANGO_SECRET_KEY`
- [ ] Configure proper `ALLOWED_HOSTS`
- [ ] Enable HTTPS (automatic on GCP)
- [ ] Use strong database passwords
- [ ] Enable Cloud Armor for DDoS protection
- [ ] Set up Cloud IAM roles properly
- [ ] Enable Cloud Logging and Monitoring

## Troubleshooting

### Build Failures

1. Check Cloud Build logs:
```bash
gcloud builds list --limit 5
gcloud builds log BUILD_ID
```

2. Verify Dockerfile syntax
3. Check dependencies in requirements.txt

### Database Connection Issues

1. Verify Supabase credentials
2. Check if Supabase project is active
3. Test connection from Cloud Shell:
```bash
psql "postgresql://postgres:password@db.project.supabase.co:6543/postgres"
```

### Application Errors

1. Check application logs
2. Verify environment variables
3. Test locally with production settings
4. Check static files are collected

## Backup and Recovery

### Database Backups

Supabase provides automatic backups. To create manual backup:

1. Go to Supabase Dashboard
2. Navigate to Database > Backups
3. Create manual backup

### Application Backups

Your code should be in version control (Git). For application state:

```bash
gcloud app versions list
gcloud app versions describe VERSION_ID
```

## Scaling

### App Engine

Modify `app.yaml`:

```yaml
automatic_scaling:
  target_cpu_utilization: 0.65
  min_instances: 1
  max_instances: 10
  target_throughput_utilization: 0.6
```

### Cloud Run

```bash
gcloud run services update django-todo \
  --min-instances 1 \
  --max-instances 10 \
  --concurrency 80
```

## Custom Domain

### Add Custom Domain (Both platforms)

1. Verify domain ownership in Google Cloud Console
2. Add custom domain mapping
3. Update DNS records

```bash
gcloud app domain-mappings create "www.yourdomain.com" --certificate-management=AUTOMATIC
```

## Next Steps

1. Set up monitoring and alerts
2. Configure custom domain
3. Enable Cloud CDN for static files
4. Set up CI/CD pipeline
5. Implement backup strategy
6. Configure Cloud Armor for security

## Support

For issues:
- Google Cloud Documentation: https://cloud.google.com/docs
- Django Documentation: https://docs.djangoproject.com
- Supabase Documentation: https://supabase.com/docs

## Useful Commands

```bash
gcloud app browse
gcloud app logs tail
gcloud app deploy
gcloud app versions list
gcloud app services list

gcloud run services list
gcloud run services describe SERVICE_NAME
gcloud run services delete SERVICE_NAME
```
