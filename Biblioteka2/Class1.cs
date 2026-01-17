using System;

namespace Biblioteka2
{
    public class Kierownica
    {
        public const string Nazwa = "Auto z Bbiblioteka2";
        public static readonly string Nazwa1 = "Auto z Bbiblioteka2 dodany przez NUGET";

    }
        public class Auto
        {
        
            public Auto(Kierownica kierownica)
        {
#if NET461
    Console.WriteLine("Konstruktor klasy Class1 z Biblioteka2 w NET 461");
#else
            Console.WriteLine("Konstruktor klasy Class1 z Biblioteka2 w NET 9");
#endif
        }
    }
}

        

