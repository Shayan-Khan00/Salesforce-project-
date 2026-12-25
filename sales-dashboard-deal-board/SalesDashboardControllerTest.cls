/**
 * SalesDashboardControllerTest
 */
@isTest
private class SalesDashboardControllerTest {

    @testSetup
    static void setup() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        insert new List<Opportunity>{
            new Opportunity(
                Name = 'Won Deal', AccountId = acc.Id, Amount = 100000,
                StageName = 'Closed Won', CloseDate = Date.today()),
            new Opportunity(
                Name = 'Lost Deal', AccountId = acc.Id, Amount = 50000,
                StageName = 'Closed Lost', CloseDate = Date.today()),
            new Opportunity(
                Name = 'Open Deal', AccountId = acc.Id, Amount = 75000,
                StageName = 'Qualification', CloseDate = Date.today())
        };
    }

    @isTest
    static void testGetDashboardData() {
        Test.startTest();
        SalesDashboardController.DashboardData data =
            SalesDashboardController.getDashboardData();
        Test.stopTest();

        System.assertEquals(75000, data.totalPipeline);
        System.assertEquals(100000, data.closedWonAmount);
        System.assertEquals(50.0, data.winRate);
        System.assertEquals(3, data.stages.size());
    }

    @isTest
    static void testGetDealsByStage() {
        Test.startTest();
        List<Opportunity> deals =
            SalesDashboardController.getDealsByStage('Closed Won');
        Test.stopTest();

        System.assertEquals(1, deals.size());
        System.assertEquals('Won Deal', deals[0].Name);
    }
}
