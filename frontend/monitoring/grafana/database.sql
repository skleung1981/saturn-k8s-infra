CREATE DATABASE grafana;
CREATE USER grafana WITH PASSWORD '<Enter your password>';
GRANT ALL PRIVILEGES ON DATABASE grafana TO grafana;

-- Connect to grafana
GRANT ALL ON SCHEMA public TO grafana;
GRANT ALL ON SCHEMA public TO public;
ALTER DATABASE grafana OWNER TO grafana;