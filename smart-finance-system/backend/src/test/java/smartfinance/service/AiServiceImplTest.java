package smartfinance.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;
import smartfinance.config.AiServiceConfig;
import smartfinance.dto.request.AiClassificationRequest;
import smartfinance.dto.response.AiClassificationResponse;
import smartfinance.service.impl.AiServiceImpl;

import static org.mockito.Mockito.mock;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class AiServiceImplTest {

    private RestClient restClient;
    private AiServiceConfig aiServiceConfig;
    private SpendingContextService spendingContextService;
    private AiServiceImpl aiService;

    @BeforeEach
    void setUp() {
        restClient = mock(RestClient.class);
        aiServiceConfig = mock(AiServiceConfig.class);
        spendingContextService = mock(SpendingContextService.class);

        aiService = new AiServiceImpl(
                restClient,
                aiServiceConfig,
                spendingContextService
        );
    }

    @Test
    void classifyTransaction_ShouldReturnAiClassificationResponse_WhenAiServiceSuccess() {
        AiClassificationRequest request = new AiClassificationRequest();
        request.setDescription("trà sữa 45k");

        AiClassificationResponse expectedResponse = new AiClassificationResponse();
        expectedResponse.setPredictedCategory("Ăn uống");
        expectedResponse.setPredictedType("EXPENSE");
        expectedResponse.setConfidence(0.9);
        expectedResponse.setMatchedKeyword("trà sữa");

        RestClient.RequestBodyUriSpec requestBodyUriSpec =
                mock(RestClient.RequestBodyUriSpec.class);

        RestClient.RequestBodySpec requestBodySpec =
                mock(RestClient.RequestBodySpec.class);

        RestClient.ResponseSpec responseSpec =
                mock(RestClient.ResponseSpec.class);

        when(aiServiceConfig.getBaseUrl()).thenReturn("http://localhost:8000");

        when(restClient.post()).thenReturn(requestBodyUriSpec);

        when(requestBodyUriSpec.uri(anyString()))
                .thenReturn(requestBodySpec);

        when(requestBodySpec.body(any(AiClassificationRequest.class)))
                .thenReturn(requestBodySpec);

        when(requestBodySpec.retrieve())
                .thenReturn(responseSpec);

        when(responseSpec.body(AiClassificationResponse.class))
                .thenReturn(expectedResponse);

        AiClassificationResponse response = aiService.classifyTransaction(request);

        assertNotNull(response);
        assertEquals("Ăn uống", response.getPredictedCategory());
        assertEquals("EXPENSE", response.getPredictedType());
        assertEquals(0.9, response.getConfidence());
        assertEquals("trà sữa", response.getMatchedKeyword());

        verify(aiServiceConfig, times(1)).getBaseUrl();
        verify(restClient, times(1)).post();

        verify(requestBodyUriSpec, times(1))
                .uri("http://localhost:8000/api/classify-transaction");

        verify(requestBodySpec, times(1))
                .body(request);

        verify(requestBodySpec, times(1))
                .retrieve();

        verify(responseSpec, times(1))
                .body(AiClassificationResponse.class);
    }

@Test
void classifyTransaction_ShouldReturnFallback_WhenAiServiceFails() {
    AiClassificationRequest request = new AiClassificationRequest();
    request.setDescription("trà sữa 45k");

    when(restClient.post()).thenThrow(new RuntimeException("Connection refused"));

    AiClassificationResponse response = aiService.classifyTransaction(request);

    assertNotNull(response);
    assertNull(response.getPredictedCategory());
    assertEquals("EXPENSE", response.getPredictedType());
    assertEquals(0.0, response.getConfidence());

    verify(restClient, times(1)).post();
}
}