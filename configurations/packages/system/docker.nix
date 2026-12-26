{ ... }:

{
    # Rootless: access to the regular Docker daemon is equivalent to passwordless root
    virtualisation.docker.rootless = {
        enable = true;
        setSocketVariable = true;
    };
}
