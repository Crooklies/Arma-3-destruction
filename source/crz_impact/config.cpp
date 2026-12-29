class CfgPatches {
    class crz_impact {
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = {"A3_Functions_F"};
    };
};
class CfgFunctions {
    class CRZ {
        class impact {
            file = "\crz_impact";
            class init {postInit = 1;};
            class register {};
            class contact {};
            class tick {};
            class impact {};
            class sparks {};
            class inspect {};
            class profile {};
            class audit {};
        };
    };
};
