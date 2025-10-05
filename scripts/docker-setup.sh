#!/bin/bash

# Workout Tracker Docker Development Setup Script
# This script sets up a complete local development environment

set -e

echo "🚀 Setting up Workout Tracker Docker Development Environment"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    print_error "Docker is not running. Please start Docker and try again."
    exit 1
fi

print_success "Docker is running"

# Check if docker-compose is installed
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed. Please install Docker Compose and try again."
    exit 1
fi

print_success "Docker Compose is available"

# Create necessary directories
print_info "Creating necessary directories..."
mkdir -p docker/{ssl,logs}
mkdir -p backend/{logs,uploads}

# Create environment file
if [ ! -f .env ]; then
    print_info "Creating .env file..."
    cat > .env << EOF
# Database Configuration
DATABASE_URL=postgresql://postgres:postgres123@localhost:5432/workout_tracker_dev
DATABASE_URL_DOCKER=postgresql://postgres:postgres123@postgres:5432/workout_tracker_dev

# Redis Configuration
REDIS_URL=redis://:redis123@localhost:6379/0
REDIS_URL_DOCKER=redis://:redis123@redis:6379/0

# API Configuration
API_BASE_URL=http://localhost:8000
API_BASE_URL_DOCKER=http://localhost:8000

# Authentication
JWT_SECRET=dev-jwt-secret-change-in-production
GOOGLE_CLIENT_ID=your-google-client-id
GOOGLE_CLIENT_SECRET=your-google-client-secret

# AWS Configuration (for local MinIO)
AWS_ACCESS_KEY_ID=dev-access-key
AWS_SECRET_ACCESS_KEY=dev-secret-key
AWS_REGION=us-west-2
S3_BUCKET=workout-tracker-dev-uploads
S3_ENDPOINT=http://localhost:9000

# Development Settings
ENVIRONMENT=development
DEBUG=true
LOG_LEVEL=debug

# CORS Configuration
CORS_ORIGINS=http://localhost:3000,http://localhost:8080,http://localhost:8000

# Rate Limiting
RATE_LIMIT_REQUESTS=100
RATE_LIMIT_WINDOW=60

# Cache Settings
CACHE_TTL=3600
CACHE_MAX_SIZE=1000

# Security Settings
BCRYPT_ROUNDS=12
SESSION_TIMEOUT=3600

# File Upload Settings
MAX_FILE_SIZE=10485760
ALLOWED_FILE_TYPES=jpg,jpeg,png,pdf
EOF
    print_success ".env file created"
fi

# Create database initialization script
if [ ! -f docker/init-db.sql ]; then
    print_info "Creating database initialization script..."
    mkdir -p docker
    cat > docker/init-db.sql << EOF
-- Workout Tracker Database Initialization
-- Create database if it doesn't exist
SELECT 'CREATE DATABASE workout_tracker_dev'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'workout_tracker_dev')
\gexec

-- Connect to the database
\c workout_tracker_dev

-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- Create database users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    avatar TEXT,
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create user preferences table
CREATE TABLE IF NOT EXISTS user_preferences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    units VARCHAR(10) DEFAULT 'metric',
    default_rest_time INTEGER DEFAULT 60,
    show_instructions BOOLEAN DEFAULT true,
    play_timer_sounds BOOLEAN DEFAULT true,
    auto_save_interval INTEGER DEFAULT 30,
    theme VARCHAR(20) DEFAULT 'system',
    notifications JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id)
);

-- Create exercises table
CREATE TABLE IF NOT EXISTS exercises (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(50) NOT NULL,
    muscle_groups TEXT[],
    equipment TEXT[],
    instructions TEXT[],
    difficulty VARCHAR(20) DEFAULT 'intermediate',
    duration INTEGER,
    sets INTEGER,
    reps INTEGER,
    weight DECIMAL(5,2),
    distance DECIMAL(8,2),
    calories_per_minute INTEGER,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create workouts table
CREATE TABLE IF NOT EXISTS workouts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    duration INTEGER,
    total_volume DECIMAL(10,2),
    total_calories INTEGER,
    difficulty VARCHAR(20) DEFAULT 'intermediate',
    status VARCHAR(20) DEFAULT 'planned',
    rest_time INTEGER DEFAULT 60,
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create exercise entries table
CREATE TABLE IF NOT EXISTS exercise_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    workout_id UUID REFERENCES workouts(id) ON DELETE CASCADE,
    exercise_id UUID REFERENCES exercises(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    notes TEXT,
    order_index INTEGER DEFAULT 0,
    duration INTEGER,
    total_volume DECIMAL(10,2),
    total_calories INTEGER,
    rest_time INTEGER,
    status VARCHAR(20) DEFAULT 'planned',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create workout sets table
CREATE TABLE IF NOT EXISTS workout_sets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    exercise_entry_id UUID REFERENCES exercise_entries(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    set_number INTEGER NOT NULL,
    type VARCHAR(50) DEFAULT 'strength',
    weight DECIMAL(5,2),
    reps INTEGER,
    duration INTEGER,
    distance DECIMAL(8,2),
    work_time INTEGER,
    rest_time INTEGER,
    notes TEXT,
    completed BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create feedback table
CREATE TABLE IF NOT EXISTS feedback (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    status VARCHAR(20) DEFAULT 'pending',
    device_info JSONB,
    app_logs JSONB,
    screenshot_url TEXT,
    email VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_workouts_user_id ON workouts(user_id);
CREATE INDEX IF NOT EXISTS idx_workouts_status ON workouts(status);
CREATE INDEX IF NOT EXISTS idx_exercise_entries_workout_id ON exercise_entries(workout_id);
CREATE INDEX IF NOT EXISTS idx_workout_sets_exercise_entry_id ON workout_sets(exercise_entry_id);
CREATE INDEX IF NOT EXISTS idx_feedback_user_id ON feedback(user_id);
CREATE INDEX IF NOT EXISTS idx_feedback_status ON feedback(status);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add updated_at triggers
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_workouts_updated_at ON workouts;
CREATE TRIGGER update_workouts_updated_at
    BEFORE UPDATE ON workouts
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_exercises_updated_at ON exercises;
CREATE TRIGGER update_exercises_updated_at
    BEFORE UPDATE ON exercises
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Insert sample data
INSERT INTO exercises (name, category, muscle_groups, equipment, description, difficulty) VALUES
('Bench Press', 'strength', ARRAY['chest', 'triceps'], ARRAY['barbell', 'dumbbell'], 'Compound exercise for chest development', 'intermediate'),
('Squat', 'strength', ARRAY['legs', 'glutes'], ARRAY['barbell'], 'Compound exercise for leg development', 'intermediate'),
('Deadlift', 'strength', ARRAY['back', 'legs', 'glutes'], ARRAY['barbell'], 'Compound exercise for full body strength', 'advanced'),
('Push-up', 'strength', ARRAY['chest', 'shoulders', 'triceps'], ARRAY['bodyweight'], 'Bodyweight exercise for upper body', 'beginner'),
('Running', 'cardio', ARRAY['legs', 'cardio'], ARRAY['none'], 'Cardio exercise for endurance', 'beginner')
ON CONFLICT DO NOTHING;

-- Create database view for workout statistics
CREATE OR REPLACE VIEW workout_statistics AS
SELECT
    w.id as workout_id,
    w.name as workout_name,
    w.duration,
    w.total_volume,
    w.total_calories,
    w.status,
    w.start_time,
    w.end_time,
    COUNT(DISTINCT ee.id) as exercise_count,
    COUNT(DISTINCT ws.id) as set_count,
    AVG(ws.reps) as avg_reps,
    AVG(ws.weight) as avg_weight,
    MAX(ws.weight) as max_weight,
    SUM(ws.weight * ws.reps) as total_volume_sets
FROM workouts w
LEFT JOIN exercise_entries ee ON w.id = ee.workout_id
LEFT JOIN workout_sets ws ON ee.id = ws.exercise_entry_id
GROUP BY w.id, w.name, w.duration, w.total_volume, w.total_calories, w.status, w.start_time, w.end_time;

-- Grant permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON SCHEMA public TO postgres;

-- Vacuum analyze for better performance
VACUUM ANALYZE;

-- Display setup completion
SELECT 'Database setup completed successfully!' as message;
EOF
    print_success "Database initialization script created"
fi

# Stop existing containers if running
print_info "Stopping existing containers..."
docker-compose -f docker-compose.dev.yml down

# Build and start services
print_info "Building and starting services..."
docker-compose -f docker-compose.dev.yml up --build -d

# Wait for services to be ready
print_info "Waiting for services to be ready..."
sleep 10

# Check service health
print_info "Checking service health..."
docker-compose -f docker-compose.dev.yml ps

# Run database migrations (if needed)
print_info "Running database migrations..."
docker-compose -f docker-compose.dev.yml exec -T api python -m alembic upgrade head

# Create admin user for testing
print_info "Creating test admin user..."
docker-compose -f docker-compose.dev.yml exec -T api python -c "
from app.core.security import get_password_hash
from app.database import get_db
from app.models.user import User
from app.schemas.user import UserCreate
from sqlalchemy.orm import Session

db = next(get_db())
admin_user = User(
    email='admin@workout-tracker.dev',
    name='Admin User',
    hashed_password=get_password_hash('admin123'),
    is_active=True,
    is_superuser=True
)
db.add(admin_user)
db.commit()
db.refresh(admin_user)
print(f'Admin user created with ID: {admin_user.id}')
"

# Display access information
print_success "🎉 Docker Development Environment Setup Complete!"
echo ""
print_info "Access Information:"
echo "  🌐 API Server: http://localhost:8000"
echo "  📊 API Documentation: http://localhost:8000/docs"
echo "  🗄️  Database: localhost:5432 (postgres/postgres123)"
echo "  📊 Adminer (DB UI): http://localhost:8080"
echo "  🔗 Redis: localhost:6379"
echo "  📊 Redis Commander: http://localhost:8081"
echo "  📁 MinIO (S3): http://localhost:9000"
echo "  📁 MinIO Console: http://localhost:9001"
echo "  🌐 Nginx: http://localhost (optional)"
echo ""
print_info "Development Commands:"
echo "  🔄 View logs: docker-compose -f docker-compose.dev.yml logs -f"
echo "  🛑 Stop services: docker-compose -f docker-compose.dev.yml down"
echo "  🔄 Restart services: docker-compose -f docker-compose.dev.yml restart"
echo "  🔧 Enter API container: docker-compose -f docker-compose.dev.yml exec api bash"
echo "  📊 View database: docker-compose -f docker-compose.dev.yml exec postgres psql -U postgres -d workout_tracker_dev"
echo ""
print_warning "Note: This is a development environment. Do NOT use in production!"
print_success "Setup complete! Your local development environment is ready to use."