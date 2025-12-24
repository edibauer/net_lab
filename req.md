### init
```dockerfile
FROM ubuntu:latest

# Instalar OpenSSH Server
RUN apt-get update && \
    apt-get install -y openssh-server && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Crear el directorio para SSH
RUN mkdir /var/run/sshd

# Crear usuario para SFTP
RUN useradd -m -s /bin/bash sftpuser && \
    echo "sftpuser:password123" | chpasswd

# Configurar SSH para permitir SFTP
RUN echo "Subsystem sftp /usr/lib/openssh/sftp-server" >> /etc/ssh/sshd_config && \
    echo "PermitRootLogin no" >> /etc/ssh/sshd_config && \
    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config

# Exponer puerto SSH
EXPOSE 22

CMD ["/usr/sbin/sshd", "-D"]
```

```dockerfile
version: '3.8'

services:
  sftp-container-1:
    build: .
    container_name: sftp-server-1
    network_mode: "host"
    environment:
      - SSH_PORT=2221
    command: /bin/bash -c "sed -i 's/#Port 22/Port 2221/' /etc/ssh/sshd_config && /usr/sbin/sshd -D"
    volumes:
      - sftp-data-1:/home/sftpuser

  sftp-container-2:
    build: .
    container_name: sftp-server-2
    network_mode: "host"
    environment:
      - SSH_PORT=2222
    command: /bin/bash -c "sed -i 's/#Port 22/Port 2222/' /etc/ssh/sshd_config && /usr/sbin/sshd -D"
    volumes:
      - sftp-data-2:/home/sftpuser

volumes:
  sftp-data-1:
  sftp-data-2:
```

- building
```bash
# Construir las imágenes
docker-compose build

# Levantar los contenedores
docker-compose up -d

# Verificar que estén corriendo
docker-compose ps

```

- dockerfile with client
```dockerfile
FROM ubuntu:latest

# Instalar OpenSSH Server y Cliente
RUN apt-get update && \
    apt-get install -y openssh-server openssh-client && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Crear el directorio para SSH
RUN mkdir /var/run/sshd

# Crear usuario para SFTP
RUN useradd -m -s /bin/bash sftpuser && \
    echo "sftpuser:password123" | chpasswd

# Configurar SSH para permitir SFTP
RUN echo "Subsystem sftp /usr/lib/openssh/sftp-server" >> /etc/ssh/sshd_config && \
    echo "PermitRootLogin no" >> /etc/ssh/sshd_config && \
    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config

# Exponer puerto SSH
EXPOSE 22

CMD ["/usr/sbin/sshd", "-D"]

```

- rebuild
```bash
docker-compose down
docker-compose build
docker-compose up -d

```



