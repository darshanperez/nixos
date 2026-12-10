{ inputs, config, lib, pkgs, ... }:

{
	# VIDEO DRIVERS =-------------------------=

    hardware = {
        graphics = {
            enable = true;
            enable32Bit = true;
        };
    };
    environment.systemPackages = with pkgs; [
        mesa  # Drivers OpenGL/Vulkan
        mesa.opencl
        mesa-demos  # OpenGL
        vulkan-tools  # Vulkan
        vulkan-validation-layers
    ];
    services.xserver.videoDrivers = [ "amdgpu" ];


    # POWER MANAGEMENT =---------------------------=

    powerManagement.enable = true;
	services.tlp = {
		enable = true;
		settings = {
			# Disbale power management for WiFi
			WIFI_PWR_ON_AC = "off";
			WIFI_PWR_ON_BAT = "off";
			# Disable power management for PCIe (only my for my laptop)
			RUNTIME_PM_ON_AC = "auto";
			RUNTIME_PM_ON_BAT = "auto";
			# Exclude WiFi Hardware from power management
			RUNTIME_PM_DRIVER_DENYLIST = "rtw88_8821ce rtw_8821ce";
			# Don't autosuspend the USB Bluetooth radio (RTL8821CE BT side, 0bda:c829)
			USB_EXCLUDE_BTUSB = 1;
		};
	};

	services.upower = {
		enable = true;
		percentageLow = 15;
		percentageCritical = 8;
		percentageAction = 3;
		criticalPowerAction = "PowerOff";  # Solo apagar cuando llegue a 5%
	};


    # BLUETOOTH =-------------------------=

    hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings.General = {
            Privacy = "device";
            JustWorksRepairing = "always";
            FastConnectable = true;
			ControllerMode = "dual";
        };
    };
    services.blueman.enable = true; 
    hardware.xpadneo.enable = true; # Enable the xpadneo driver for Xbox One wireless controller


    # SOUND =-----------------------------=

    security.rtkit.enable = true;
    services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        jack.enable = true;
		wireplumber.enable = true;
		# config for better audio quality
		wireplumber.extraConfig.bluetoothEnhancements = {
			"monitor.bluez.properties" = {
				"bluez5.enable-sbc-xq" = true;
				"bluez5.enable-hw-volume" = true;
				"bluez5.enable-ldac" = true;
				"bluez5.enable-aac" = true;
				"bluez5.headset-roles" = [ ];
				"bluez5.autoswitch-profile" = false;
			};
		};
		wireplumber.extraConfig.forceA2DP = {
			"monitor.bluez.rules" = [
			{
				matches = [
				{ "device.name" = "~bluez_card.*"; }
				];
				actions = {
					update-props = {
						"bluez5.auto-connect" = [ "a2dp_sink" ];
					};
				};
			}
			];
		};
		# Keep BT sinks open: suspending after silence and re-opening the A2DP
		# transport makes the headphones emit a click/"pip" when audio resumes.
		wireplumber.extraConfig.bluetoothNoSuspend = {
			"monitor.bluez.rules" = [
			{
				matches = [
				{ "node.name" = "~bluez_output.*"; }
				];
				actions = {
					update-props = {
						"session.suspend-timeout-seconds" = 0;
					};
				};
			}
			];
		};
    };


    # NETWORK =--------------------------=

    networking.networkmanager.enable = true;
	  networking.networkmanager.wifi.powersave = false;

    time.timeZone = "America/Regina";
    services.timesyncd.enable = true;

	# Using firewalld instead of the simple nixos firewall so we can scope
	# open ports to trusted home networks (zone "home") while any other
	# network (public wifi, etc) stays fully locked down (zone "public").
	# Connection -> zone binding is done per-SSID via NetworkManager
	# (connection.zone), not in this file. See README/notes for the nmcli
	# commands used to bind the home SSIDs to the "home" zone.
	networking.firewall.enable = false;
	networking.nftables.enable = true;
	boot.kernel.sysctl."net.ipv4.conf.all.rp_filter" = 1; # loose reverse-path filtering (docker/libvirtd bridges)

	services.firewalld = {
		enable = true;
		settings = {
			DefaultZone = "public";
			IPv6_rpfilter = "loose";
		};
		zones = {
			# Any network not explicitly bound to "home" (public wifi, hotspots, etc):
			# nothing inbound, packets dropped silently.
			public = {
				target = "DROP";
			};
			# Bound to the home SSIDs (Mochis-*/Midas-*) via `nmcli connection modify <SSID> connection.zone home`.
			# Fully trusted, same as the old `trustedInterfaces = [ "wlp2s0" ]` behaviour
			# (needed for Google Cast's stream, which chokes under the "public" zone's
			# conntrack/DROP filtering), but now scoped to the verified home SSIDs instead
			# of "any network using this wifi card".
			home = {
				target = "ACCEPT";
			};
		};
	};

	systemd.services.NetworkManager-wait-online.enable = false;


    # BOTTING =--------------------------=

    boot = {
        extraModulePackages = with config.boot.kernelPackages; [ xpadneo ];
        extraModprobeConfig = ''
			# RTL8821CE is a WiFi+BT combo sharing one antenna. WiFi deep power
			# save (LPS deep) and PCIe ASPM break BT coexistence -> A2DP glitches.
			options rtw88_core disable_lps_deep=Y
			options rtw88_pci disable_aspm=Y
			# Keep the BT USB radio awake while streaming
			options btusb enable_autosuspend=N
			# Removed: `bluetooth disable_ertm=Y` (xpadneo doesn't need it on kernel >= 5.12,
			# and it causes the L2CAP_OPTIONS errors in bluetoothd), `rtw88_8821ce disable_msi`
			# (wrong module, kernel ignored it) and `rtw_8821ce ant_sel` (module doesn't exist).
        '';
        # connect xbox controller
    };
    

    #NAME OF THE SYSTEM
    networking.hostName = "dash"; # hostname.
}
