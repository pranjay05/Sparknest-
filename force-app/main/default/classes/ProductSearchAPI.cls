@RestResource(urlMapping='/sparknest/products/*')

global with sharing class ProductSearchAPI {
 
    global class ProductWrapper {
 
        public Id id;

        public String name;

        public String category;

        public Decimal price;

        public String description;
 
        public ProductWrapper(Product2 p){

            id = p.Id;

            name = p.Name;

            category = p.Product_Category__c;

            price = p.Price__c;

            description = p.Description;

        }

    }
 
    @HttpGet

    global static List<ProductWrapper> searchProducts(){
 
        RestRequest req = RestContext.request;
 
        String keyword = req.params.get('keyword');

        String category = req.params.get('category');
 
        Integer limitSize = 10;

        Integer offsetSize = 0;
 
        if(String.isNotBlank(req.params.get('limit')))

            limitSize = Integer.valueOf(req.params.get('limit'));
 
        if(String.isNotBlank(req.params.get('offset')))

            offsetSize = Integer.valueOf(req.params.get('offset'));
 
        String query =

            'SELECT Id, Name, Product_Category__c, Price__c, Description ' +

            'FROM Product2 WHERE IsActive = true';
 
        if(String.isNotBlank(keyword)){

            query += ' AND Name LIKE \'%' +

                String.escapeSingleQuotes(keyword) +

                '%\'';

        }
 
        if(String.isNotBlank(category)){

            query += ' AND Product_Category__c = \'' +

                String.escapeSingleQuotes(category) +

                '\'';

        }
 
        query += ' ORDER BY Name';

        query += ' LIMIT ' + limitSize;

        query += ' OFFSET ' + offsetSize;
 
        List<Product2> products = Database.query(query);
 
        List<ProductWrapper> result = new List<ProductWrapper>();
 
        for(Product2 p : products){

            result.add(new ProductWrapper(p));

        }
 
        return result;

    }

}