FROM python:3.14-alpine
# Print log lines straight away instead of holding them in a buffer.
ENV PYTHONUNBUFFERED=1
COPY app.py /app/app.py
USER nobody
CMD ["python", "/app/app.py"]
