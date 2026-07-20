public class CollectionPractice {
    public static void name(){
        List<String> CustomerName = new List<String>();
        CustomerName.add('Pranjay');
        CustomerName.add('Sudhanshu');
        CustomerName.add('Ayush');
        CustomerName.add('Ujjawal');
        CustomerName.add('Pranjay');

        
        for(String Custom : CustomerName){
            System.debug(Custom);
        }
        
        Set<String> email =new Set<String>();
        email.add('pranjay@gmail.com');
        email.add('Sudhanshu@gmail.com');
        email.add('Ayush@gmail.com');
        email.add('Ujjawal@gmail.com');
        email.add('pranjay@gmail.com');
        
        System.debug(email);
        
        Map<Integer,String> IdToName = new Map<Integer,String>();
        IdToName.put(1,'pranjay');
        IdToName.put(2,'sudhanshu');
        IdToName.put(3,'ayush');
        IdToName.put(4,'ujjawal');
       	System.debug(IdToName);
        
    }
    
    
}