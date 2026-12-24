/**
 * SalesDashboardController
 * Supplies pipeline summary data to the dealBoard LWC.
 */
public with sharing class SalesDashboardController {

    public class StageSummary {
        @AuraEnabled public String stageName;
        @AuraEnabled public Integer dealCount;
        @AuraEnabled public Decimal totalAmount;

        public StageSummary(String stageName, Integer dealCount, Decimal totalAmount) {
            this.stageName = stageName;
            this.dealCount = dealCount;
            this.totalAmount = totalAmount;
        }
    }

    public class DashboardData {
        @AuraEnabled public Decimal totalPipeline;
        @AuraEnabled public Decimal closedWonAmount;
        @AuraEnabled public Decimal winRate;
        @AuraEnabled public List<StageSummary> stages;
    }

    @AuraEnabled(cacheable=true)
    public static DashboardData getDashboardData() {
        DashboardData data = new DashboardData();
        data.stages = new List<StageSummary>();
        data.totalPipeline = 0;
        data.closedWonAmount = 0;

        Integer wonCount = 0;
        Integer closedCount = 0;

        for (AggregateResult ar : [
            SELECT StageName stage, COUNT(Id) cnt, SUM(Amount) total
            FROM Opportunity
            WHERE CloseDate = THIS_YEAR
            GROUP BY StageName
        ]) {
            String stage = (String) ar.get('stage');
            Integer cnt = (Integer) ar.get('cnt');
            Decimal total = (Decimal) ar.get('total');
            if (total == null) {
                total = 0;
            }

            data.stages.add(new StageSummary(stage, cnt, total));

            if (stage == 'Closed Won') {
                data.closedWonAmount = total;
                wonCount = cnt;
                closedCount += cnt;
            } else if (stage == 'Closed Lost') {
                closedCount += cnt;
            } else {
                data.totalPipeline += total;
            }
        }

        data.winRate = closedCount > 0
            ? (Decimal.valueOf(wonCount) / closedCount * 100).setScale(1)
            : 0;

        return data;
    }

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> getDealsByStage(String stageName) {
        return [
            SELECT Id, Name, Amount, CloseDate, Account.Name, Owner.Name
            FROM Opportunity
            WHERE StageName = :stageName
            AND CloseDate = THIS_YEAR
            ORDER BY Amount DESC
            LIMIT 50
        ];
    }
}
