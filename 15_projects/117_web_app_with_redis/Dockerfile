FROM python:3.14-alpine
WORKDIR /app
COPY app.py .
# Run as a user without root's powers.
USER nobody
EXPOSE 8000
CMD ["python", "-u", "app.py"]
