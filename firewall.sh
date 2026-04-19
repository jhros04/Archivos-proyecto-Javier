#!/bin/bash
# script del firewall

# limpiamos cualquier regla vieja
iptables -F
iptables -t nat -F

# ponemos las políticas por defecto
iptables -P INPUT DROP
iptables -P OUTPUT ACCEPT
iptables -P FORWARD ACCEPT

# permitimos que la maquina hable consigo misma
iptables -A INPUT -i lo -j ACCEPT

# no cortar las conexiones ya establecidas
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# permitir el ssh en la red interna para poder seguir trabajando desde el cliente y no quedarnos fuera
iptables -A INPUT -p tcp --dport 22 -s 192.168.100.0/24 -j ACCEPT

# permitir el acceso al proxy squid desde la red internet
iptables -A INPUT -p tcp --dport 3128 -s 192.168.100.0/24 -j ACCEPT

# activamos el nat para dar internet a la lan
sysctl -w net.ipv4.ip_forward=1
iptables -t nat -A POSTROUTING -s 192.168.100.0/24 -o enp0s3 -j MASQUERADE
echo “Reglas de Firewall aplicadas correctamente.”
