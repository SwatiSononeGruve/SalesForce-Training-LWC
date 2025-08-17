public class SimpleInterestCalculator {
    public class InputValues {
        @InvocableVariable(required=true)
        public Decimal principal; // P
        
        @InvocableVariable(required=true)
        public Decimal rate; // R 
        
        @InvocableVariable(required=true)
        public Decimal vartime; // T
    }
     public class OutputValues {
        @InvocableVariable
        public Decimal simpleInterest;
    }
    @InvocableMethod(label='Calculate Simple Interest' description='Calculates simple interest from principal, rate, and time.')
    public static List<OutputValues> calculate(List<InputValues> inputs) {
        List<OutputValues> results = new List<OutputValues>();
        
        for (InputValues input : inputs) {
            OutputValues output = new OutputValues();
            
            // Formula: SI = (P * R * T) / 100
            output.simpleInterest = (input.principal * input.rate * input.vartime) / 100;
            
            results.add(output);
        }
        
        return results;
    }
}