package com.jingjie.config;

import org.springframework.boot.CommandLineRunner;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.support.EncodedResource;
import org.springframework.jdbc.datasource.init.ScriptUtils;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class DatabaseBootstrap implements CommandLineRunner {

    private final DataSource dataSource;

    public DatabaseBootstrap(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public void run(String... args) throws Exception {
        try (Connection connection = dataSource.getConnection()) {
            if (isInitialized(connection)) {
                return;
            }
            ScriptUtils.executeSqlScript(connection, new EncodedResource(
                    new ClassPathResource("deployment-sql/jingjie.sql"), StandardCharsets.UTF_8));
            ScriptUtils.executeSqlScript(connection, new EncodedResource(
                    new ClassPathResource("deployment-sql/update_100_products.sql"), StandardCharsets.UTF_8));
            try (Statement statement = connection.createStatement()) {
                statement.execute("CREATE TABLE IF NOT EXISTS deployment_seed_status (id INT PRIMARY KEY, seeded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
                statement.execute("INSERT INTO deployment_seed_status (id) VALUES (1)");
            }
        }
    }

    private boolean isInitialized(Connection connection) throws Exception {
        try (Statement statement = connection.createStatement();
             ResultSet resultSet = statement.executeQuery("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'deployment_seed_status'")) {
            return resultSet.next() && resultSet.getInt(1) > 0;
        }
    }
}
