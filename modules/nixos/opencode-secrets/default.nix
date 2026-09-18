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
        model = "ds4-flash/deepseek-v4-flash";
        provider = {
          "ds4-flash" = {
            npm = "@ai-sdk/openai-compatible";
            name = "DeepSeek V4 Flash (local DS4)";
            options = {
              baseURL = "http://10.10.10.9:8000/v1";
              timeout = false;
            };
            models = {
              "deepseek-v4-flash" = {
                name = "DeepSeek V4 Flash Q2 (128K ctx, SSD streaming)";
                reasoning = true;
                tool_call = true;
                limit = {
                  context = 131072;
                  output = 32768;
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
          ngspice = {
            type = "local";
            command = [ "/home/twostone/.local/state/nix/profile/bin/ngspice-mcp" "--working-dir" "." ];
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
            command = [ "npx" "-y" "socraticode" ];
            environment = {
              DOCKER_HOST = "unix:///var/run/docker.sock";
              NPM_CONFIG_PREFIX = "/home/twostone/.npm-global";
              npm_config_prefix = "/home/twostone/.npm-global";
            };
            enabled = true;
          };
          zotero = {
            type = "local";
            command = [ "nix" "run" "/home/twostone/Projects/zotero-mcp-flake" "--" ];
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
