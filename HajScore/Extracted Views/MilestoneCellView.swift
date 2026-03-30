//
//  MilestoneCellView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//
import Foundation
import SwiftUI

struct MilestoneCellView2: View {
    
    @StateObject var viewModel = MilestonesViewModel()
    let title: String
    let numberOfChallangesRequired: Int
    let challangesRequired: [Challanges]
    let reward: String
    let milestoneId: String
    @State var show = false
    @State var showSheet = false
    
    var body: some View {
        ZStack {
            VStack() {
                Text(title)
                    .foregroundColor(.white)
                    .customFont(.largeTitle)
                    .minimumScaleFactor(0.6)
                    .padding(.top, show ? 30 : 20)
                    .padding(.bottom, show ? 20 : 0)
                       
                ZStack {
                    Circle()
                        .trim(from: 0, to: 1)
                        .stroke(Color.white.opacity(0.1), lineWidth: 20)
                        .frame(width: 80, height: 80)
                    Circle()
                        .trim(from: 0, to: (Double(viewModel.amountCompleted) / Double(numberOfChallangesRequired)))
                        .stroke(
                            
                            LinearGradient(gradient: Gradient(colors: [.red, .purple]), startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 20
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(Angle(degrees: -90))
                    
                    Text("\(viewModel.amountCompleted) / \(numberOfChallangesRequired)")
                        .customFont(.headline)
                        .foregroundColor(Color.white)
                }
                       
                Spacer()
                if show == true {
                    withAnimation {
                        VStack {
                            Text("Pris:")
                                .customFont(.headline)
                                .padding(.top)
                                .foregroundColor(.white)
                            Image(reward)
                                .resizable()
                                .frame(width: 70, height: 70)
                                .padding(5)
                            
                            Image(systemName: "info.circle")
                                .resizable()
                                .frame(width: 44, height: 44)
                                .foregroundColor(.white)
                                .onTapGesture {
                                    showSheet = true
                                }
                        }
                        .padding(.bottom)
                    }
                }
            }
            .padding()
            .padding(.top, 15)
            .frame(width: show ? 350 : 290, height: show ? 420 : 260)
            .background(
                LinearGradient(gradient: Gradient(colors: [.cyan, .mint, .indigo]), startPoint: .topLeading, endPoint: .bottomTrailing)
                    .opacity(0.7)
            )
            .cornerRadius(30)
            .animation(.spring(), value: show)
            .animation(.spring(), value: viewModel.amountCompleted)
            .onTapGesture {
                self.show.toggle()
                viewModel.getMilestoneCompletion(milestone: title)
                viewModel.isCompleted(challangesRequired: numberOfChallangesRequired, milestoneID: milestoneId, reward: reward)
            }
            .onAppear {
                viewModel.getMilestoneCompletion(milestone: title)
                viewModel.isCompleted(challangesRequired: numberOfChallangesRequired, milestoneID: milestoneId, reward: reward)
            }
            .sheet(isPresented: $showSheet, content: {
                ZStack {
                    Color("Color").edgesIgnoringSafeArea(.all)
                    ScrollView {
                        VStack {
                            Text("Utmaningar:")
                                .customFont(.largeTitle)
                                .foregroundColor(.white)
                                .padding()
                            ForEach(challangesRequired) { challange in
                                Text(challange.title)
                                    .customFont(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                            }
                        }
                    }
                }
            })
            .alert(UserError.failedLoading.description, isPresented: $viewModel.showError, actions: { })
        .alert("Du har klarat \(title)!", isPresented: $viewModel.showCompletion) { }
        }
    }
}

struct MilestoneCellView: View {
    let title: String
    var body: some View {
        ZStack {
            Image(systemName: "lock.fill")
                .resizable()
                .frame(width: 200, height: 200)
                .foregroundColor(.black)
            RoundedRectangle(cornerRadius: 30)
                .fill(
                    LinearGradient(gradient: Gradient(colors: [.cyan.opacity(0.4), .mint.opacity(0.4), .indigo.opacity(0.4)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                        .opacity(0.7)
                )
                .frame(width: 290, height: 260)
            VStack {
                Text(title)
                    .foregroundColor(.white)
                    .customFont(.largeTitle)
                    .padding(.top, 20)
                    .padding(.bottom, 15)
                Text("Kräver Platinum")
                    .customFont(.title3)
                    .foregroundColor(.white)
            }
        }
    }
}
