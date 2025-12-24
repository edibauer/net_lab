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
