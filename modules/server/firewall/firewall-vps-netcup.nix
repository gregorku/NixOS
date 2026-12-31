{
  config,
  pkgs,
  lib,
  ...
}: let
  dnat = import ./dnat-netcupVPSServer.nix;

  # všechna WireGuard rozhraní
  wgIfaces = [
    "wg1"
    "wg2"
    "wg3"
  ];

  # generátor jednoho DNAT pravidla
  genRule = iface: r: ''iifname "${iface}" tcp dport ${toString r.port} dnat ip to ${r.target}'';

  # WireGuard DNAT
  genWG = lib.mapAttrsToList (iface: rules: map (r: genRule iface r) rules) dnat.wireguard;

  wgRules = lib.flatten genWG;

  # Public interface
  publicRules = map (r: genRule "ens3" r) dnat.public;

  # všechna DNAT pravidla
  allDnatRules = lib.concatStringsSep "\n" (wgRules ++ publicRules);

  # nft syntaxe { "wg0", "wg1", ... }
  wgSet = "{ " + lib.concatStringsSep ", " (map (i: ''"${i}"'') wgIfaces) + " }";
in {
  networking.nftables.enable = true;
  networking.firewall.enable = false;

  networking.nftables.ruleset = ''
    table inet filter {

      set trusted {
        type ipv4_addr;
        flags interval;
        elements = {
          127.0.0.1/32,
          10.100.100.0/24,
          10.110.100.0/24,
          10.120.100.0/24
        };
      }

      chain input {
        type filter hook input priority filter; policy drop;

        ct state established,related accept
        iifname lo accept

        ip protocol icmp accept
        ip6 nexthdr icmpv6 accept

        # Přístup k samotnému VPS z jednotlivých WG sítí
        iifname "wg1" accept
        iifname "wg2" accept
        iifname "wg3" accept

        # SSH
        tcp dport 22 accept

        # MQTT
        tcp dport 8883 accept

        # Web
        tcp dport { 80, 443 } accept

        # NVR
        tcp dport { 8000, 8181, 8182 } accept

        # WireGuard
        udp dport { 53820, 53821, 53822 } accept

        # DNS + DHCP pro Incus
        iifname "incusbr0" udp dport { 53, 67 } accept
        iifname "incusbr0" tcp dport { 53, 8443, 8444, 9100, 9586 } accept

        # Cockpit
        tcp dport 9090 ip saddr @trusted accept
        tcp dport 9090 iifname "wg1" accept

        # HAProxy stats
        tcp dport 8404 ip saddr @trusted accept

        # Incus API
        iifname "wg1" ip saddr 10.100.100.0/24 tcp dport 8443 accept

        # Incus infrastructure 10.10.10.10
        iifname "wg1" ip saddr 10.100.100.0/24 tcp dport 9440-9456 accept

        limit rate 5/minute log prefix "FW DROP IN: "
        drop
      }

      chain forward {
        type filter hook forward priority filter; policy drop;

        ct state established,related accept

        #
        # Veškerý provoz z/do Incus bridge
        #
        iifname "incusbr0" accept
        oifname "incusbr0" accept

        # --- Rozhraní WG1 ---
        # Povolit komunikaci pouze uvnitř wg1 a přístup na internet
        iifname "wg1" oifname "wg1" accept
        #iifname "wg1" oifname "ens3" accept

        # --- Rozhraní WG2 ---
        # Pouze komunikace mezi klienty uvnitř wg2 (BEZ přístupu na internet a jiné sítě)
        iifname "wg2" oifname "wg2" accept

        # --- Rozhraní WG3 ---
        # Komunikace uvnitř wg3 + přístup na internet
        iifname "wg3" oifname "wg3" accept
        #iifname "wg3" oifname "ens3" accept

        # NVR
        iifname "ens3" oifname "wg2" ip daddr 10.110.100.200 tcp dport 8000 accept
        iifname "ens3" oifname "wg2" ip daddr 10.110.100.210 tcp dport 8181 accept
        iifname "ens3" oifname "wg2" ip daddr 10.110.100.210 tcp dport 5540 accept
        iifname "ens3" oifname "wg2" ip daddr 10.110.100.220 tcp dport 8182 accept
        iifname "ens3" oifname "wg2" ip daddr 10.110.100.220 tcp dport 5541 accept

        limit rate 5/minute log prefix "FW DROP FWD: "
        drop
      }

      chain output {
        type filter hook output priority filter; policy accept;
      }
    }

    table inet nat {

      chain prerouting {
        type nat hook prerouting priority dstnat; policy accept;

        ${allDnatRules}
      }

      chain postrouting {
        type nat hook postrouting priority srcnat; policy accept;

        # Incus -> Internet
        ip saddr 10.10.10.0/24 oifname "ens3" masquerade

        # Incus -> WireGuard
        ip saddr 10.10.10.0/24 oifname "wg1" masquerade
        ip saddr 10.10.10.0/24 oifname "wg2" masquerade
        ip saddr 10.10.10.0/24 oifname "wg3" masquerade

        # WireGuard -> Internet
        ip saddr 10.100.100.0/24 oifname "ens3" masquerade
        ip saddr 10.110.100.0/24 oifname "ens3" masquerade
        ip saddr 10.120.100.0/24 oifname "ens3" masquerade
      }
    }
  '';

  environment.systemPackages = with pkgs; [
    nftables
  ];
}
