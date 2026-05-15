package smartfinance.service;

public interface ExportService {

    byte[] exportTransactionsToCSV(String email, Integer year, Integer month);

    byte[] exportSummaryToPDF(String email, Integer year, Integer month);
}
