{ config, pkgs, ... }: {
  imports = [
    ./hosts.nix
  ];
  environment.systemPackages = with pkgs; [
    insomnia
    slack
    zoom-us
    deepchannel
    dbeaver-bin
    claude-code
    uv
    nodejs
    jq
  ];
  programs.nix-ld.enable = true;

  # OpenVPN credentials are stored encrypted in hosts/common/global/secrets.yml
  # Edit with: sops hosts/common/global/secrets.yml
  # These paths reference secrets under openvpn.boletia.{prod,staging} in secrets.yml
  sops.secrets = {
    # Production OpenVPN credentials
    "openvpn/boletia/prod/auth-user-pass" = {
      owner = "aferreira";
    };
    "openvpn/boletia/prod/ca" = {
      owner = "aferreira";
    };
    "openvpn/boletia/prod/cert" = {
      owner = "aferreira";
    };
    "openvpn/boletia/prod/key" = {
      owner = "aferreira";
    };
    "openvpn/boletia/prod/tls-auth" = {
      owner = "aferreira";
    };

    # Staging OpenVPN credentials (no tls-auth)
    "openvpn/boletia/staging/ca" = {
      owner = "aferreira";
    };
    "openvpn/boletia/staging/cert" = {
      owner = "aferreira";
    };
    "openvpn/boletia/staging/key" = {
      owner = "aferreira";
    };
  };

  services.openvpn.servers = {
    # Production OpenVPN connection
    # Credentials (ca, cert, key, tls-auth, auth-user-pass) stored in secrets.yml
    boletia = {
      config = ''
        client
        proto udp
        explicit-exit-notify
        remote 34.195.102.202 1194
        dev tun
        resolv-retry infinite
        nobind
        persist-key
        persist-tun
        remote-cert-tls server
        verify-x509-name server_FWfQwH5XxxtvMlkB name
        auth SHA256
        auth-nocache
        cipher AES-128-GCM
        tls-client
        tls-version-min 1.2
        tls-cipher TLS-ECDHE-ECDSA-WITH-AES-128-GCM-SHA256
        ignore-unknown-option block-outside-dns
        setenv opt block-outside-dns # Prevent Windows 10 DNS leak
        verb 3
        # Username/password file (contains username on line 1, password on line 2)
        # auth-user-pass ${config.sops.secrets."openvpn/boletia/prod/auth-user-pass".path}
        # Certificate Authority certificate
        ca ${config.sops.secrets."openvpn/boletia/prod/ca".path}
        # Client certificate
        cert ${config.sops.secrets."openvpn/boletia/prod/cert".path}
        # Client private key
        key ${config.sops.secrets."openvpn/boletia/prod/key".path}
        # TLS authentication key (additional security layer)
        tls-crypt ${config.sops.secrets."openvpn/boletia/prod/tls-auth".path}
      '';
      autoStart = false;
    };

    # Staging OpenVPN connection
    # Credentials (ca, cert, key) stored in secrets.yml
    # Note: staging does NOT use tls-auth
    staging = {
      config = ''
        client
        dev tun
        proto udp
        remote  vpn.plupets.com
        resolv-retry infinite
        nobind
        persist-key
        persist-tun
        # Certificate Authority certificate
        ca ${config.sops.secrets."openvpn/boletia/staging/ca".path}
        # Client certificate
        cert ${config.sops.secrets."openvpn/boletia/staging/cert".path}
        # Client private key
        key ${config.sops.secrets."openvpn/boletia/staging/key".path}
        remote-cert-tls server
        cipher AES-256-CBC
        comp-lzo
        verb 3
      '';
      autoStart = false;
    };
  };
}
