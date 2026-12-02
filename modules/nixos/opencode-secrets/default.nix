{ config, ... }:
{
  sops = {
    secrets = {
      opencode_zotero_api_key = {
        sopsFile = ../../home/desktop-base-extra/secrets.yaml;
        key = "opencode_zotero_api_key";
      };
      opencode_zotero_library_id = {
        sopsFile = ../../home/desktop-base-extra/secrets.yaml;
        key = "opencode_zotero_library_id";
      };
      opencode_zotero_library_type = {
        sopsFile = ../../home/desktop-base-extra/secrets.yaml;
        key = "opencode_zotero_library_type";
      };
    };

    templates."opencode-config" = {
      content = builtins.toJSON {
        "$schema" = "https://opencode.ai/config.json";
        plugins = [ "opencode-latex@0.2.0" ];
        model = "qwen38/qwen38-flash-next";
        agents.title.model = "qwen38/qwen38-flash-next";
        provider = {
          "qwen38" = {
            npm = "@ai-sdk/openai-compatible";
            name = "Qwen3.8 Flash Next (RTX 4090)";
            options = {
              baseURL = "http://10.10.10.9:18473/v1";
              timeout = 7200000;
              headerTimeout = 7200000;
              chunkTimeout = 7200000;
            };
            models = {
              "qwen38-flash-next" = {
                name = "Qwen3.8 Flash Next — IQ3 / MTP / 256K";
                tool_call = true;
                reasoning = false;
                temperature = true;
                modalities = {
                  input = [ "text" ];
                  output = [ "text" ];
                };
                limit = {
                  context = 262144;
                  input = 253952;
                  output = 8192;
                };
              };
            };
          };
        };
        mcp = {
          trilium = {
            type = "remote";
            url = "http://localhost:37840/mcp";
            enabled = true;
            oauth = false;
          };
          figma = {
            type = "remote";
            url = "https://mcp.figma.com/mcp";
            enabled = true;
          };
          ngspice = {
            type = "local";
            command = [
              "/home/twostone/.local/state/nix/profile/bin/ngspice-mcp"
              "--working-dir"
              "."
            ];
            enabled = true;
            timeout = 60000;
          };
          octave = {
            type = "local";
            command = [ "/home/twostone/Projects/mcps/octave/octave-server" ];
            enabled = true;
            timeout = 60000;
          };
          socraticode = {
            type = "local";
            command = [
              "npx"
              "-y"
              "socraticode"
            ];
            environment = {
              DOCKER_HOST = "unix:///var/run/docker.sock";
              NPM_CONFIG_PREFIX = "/home/twostone/.npm-global";
              npm_config_prefix = "/home/twostone/.npm-global";
            };
            enabled = true;
          };
          zotero = {
            type = "local";
            command = [
              "nix"
              "run"
              "/home/twostone/Projects/zotero-mcp-flake"
              "--"
            ];
            environment = {
              ZOTERO_API_KEY = config.sops.placeholder.opencode_zotero_api_key;
              ZOTERO_LIBRARY_ID = config.sops.placeholder.opencode_zotero_library_id;
              ZOTERO_LIBRARY_TYPE = config.sops.placeholder.opencode_zotero_library_type;
            };
            enabled = true;
            timeout = 60000;
          };
        };
      };
      owner = "twostone";
      group = "users";
      mode = "0644";
    };
  };
}
