package bci.behaviour;

import bci.user.User;
import bci.work.Work;

public class Faulty extends Behaviour{

    public Faulty(){}
    
    @Override
    public String getBehaviourName(){
        return "FALTOSO";
    }    

    public int requestLoanDuration(User u, Work w){
        return 2;
    }
}
