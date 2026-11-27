FROM python:3.12-slim

WORKDIR /app

COPY app/logsum.py .

RUN useradd --no-create-home appout \
    && mkdir -p /out \
    && chown appout:appout /out

USER appout

ENTRYPOINT ["python", "logsum.py"]
CMD ["/data/access.log", "/out"]
