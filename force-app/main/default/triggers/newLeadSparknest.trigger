trigger newLeadSparknest on Lead (before insert) {
    for(Lead l:Trigger.new){
        l.LeadSource ='website';
        l.Rating = 'Warm';
        if(String.isBlank(l.Company)){
            l.Company ='SparkNest Customer';
        }
    }
}