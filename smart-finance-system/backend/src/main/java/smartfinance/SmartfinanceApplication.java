package smartfinance;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class SmartfinanceApplication {

	public static void main(String[] args) {
		SpringApplication.run(SmartfinanceApplication.class, args);
	}

}
