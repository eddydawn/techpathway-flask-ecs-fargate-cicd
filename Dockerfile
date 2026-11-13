
# Use a stable Python runtime
FROM python:3.12-slim

# Set the working directory inside the container
WORKDIR /app

# Copy and install Python dependencies
COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the Flask application
COPY app/app.py .

# Expose the application port
EXPOSE 3000

# Start the application using Gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:3000", "app:app"]
