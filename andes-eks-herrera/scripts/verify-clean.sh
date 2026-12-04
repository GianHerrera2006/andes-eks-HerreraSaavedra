#!/usr/bin/env bash
# Verifica que no queden ALB, NAT Gateway, volúmenes EBS ni clústeres (Fase 9).
REGION="${AWS_REGION:-us-east-1}"
echo "== Clústeres EKS ==";            aws eks list-clusters --region "$REGION" --output table
echo "== Load Balancers (ALB) ==";     aws elbv2 describe-load-balancers --region "$REGION" --query 'LoadBalancers[].LoadBalancerArn' --output table
echo "== NAT Gateways activos ==";     aws ec2 describe-nat-gateways --region "$REGION" --filter Name=state,Values=pending,available --query 'NatGateways[].NatGatewayId' --output table
echo "== Volúmenes EBS ==";            aws ec2 describe-volumes --region "$REGION" --query 'Volumes[].VolumeId' --output table
echo "== IPs elásticas ==";            aws ec2 describe-addresses --region "$REGION" --query 'Addresses[].AllocationId' --output table
echo "Todas las tablas deben salir vacías."
