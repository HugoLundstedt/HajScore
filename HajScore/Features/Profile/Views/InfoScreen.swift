//
//  InfoScreen.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-10-02.
//

import SwiftUI

struct InfoScreen: View {
    @State var show = false
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                Text("Information")
                    .customFont(.largeTitle)
                    .foregroundColor(.white)
                ScrollView {
                    Group {
                        Text("1: Ladda inte upp videos som är onödigt långa, om vi märkar att detta sker kontinueligt på ditt konto så kan du bli avstängd eller få poängavdrag.")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                        Divider()
                        Text("2: Alla videos som laddas upp från ditt konto ska matcha utmaningens kriterier. Om du upptäcker att en video du ser av någon annan är felaktig, rapportera den. Uppladdning av felaktiga videoklipp straffas med att kontot kan bli avstängt.")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                            .padding(.horizontal)
                        Divider()
                        Text("3: Samtliga utmaningar du klarar ska vara gjorda av dig, ännu en gång, rapportera konton som laddar upp videos på någon annan än sig själv. Om detta förekommer kan ditt konto bli avstängt.")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                    }
                    Group {
                        Text("4: Ange ditt riktiga namn och födelseår på nästa slide. Felaktigt födelseår eller namn straffas med avstängning av konto.")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                        Divider()
                        Text("5: Kom ihåg att videorna ska vara tydliga och det ska lätt gå att se att du har klarat utmaningen!")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                        Divider()
                        Button("Klicka här för att få en tutorial av appen") {
                            show.toggle()
                        }
                        Link("Klicka för att visa användaravtalet för Haj Score.", destination: URL(string: "https://hajscore.se/wp-content/uploads/sites/1955/2023/09/Integritetspolicy-for-Haj-Score.pdf")!)
                            .padding()
                            
                        Divider()
                        Link("Klicka här för att visa apples användaravtal om prenumenationer.", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                            .padding()
                        Divider()
                        Text("Om du har några frågor eller funderingar, tveka inte på att kontakta oss på info@hajscore.se")
                            .customFont(.body)
                            .foregroundColor(.white)
                            .padding()
                    }
                }
                Spacer()
                    .frame(height: UIScreen.main.bounds.height * 0.15, alignment: .top)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                CustomBackButton()
            }
        })
        .fullScreenCover(isPresented: $show) {
            TutorialViews(showTutorial: $show)
        }
    }
}

struct InfoScreen_Previews: PreviewProvider {
    static var previews: some View {
        InfoScreen()
    }
}
