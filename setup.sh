#!/bin/bash

echo "Django Todo App Setup Script"
echo "=============================="
echo ""

if [ ! -f ".env" ]; then
    echo "Creating .env file from template..."
    cp .env.example .env
    echo "Please edit .env file with your Supabase credentials"
    echo ""
fi

echo "Installing Python dependencies..."
pip install -r requirements.txt

echo ""
echo "Running database migrations..."
python manage.py migrate

echo ""
echo "Creating static files directory..."
python manage.py collectstatic --noinput

echo ""
echo "Setup complete!"
echo ""
echo "To create an admin user, run:"
echo "  python manage.py createsuperuser"
echo ""
echo "To start the development server, run:"
echo "  python manage.py runserver"
echo ""
echo "To run with Docker, run:"
echo "  docker-compose up --build"
echo ""
