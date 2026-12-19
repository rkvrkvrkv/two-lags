// Exhaustive test of Theorem 1 on short integer vectors. No factorization,
// parity or multiplier conditions are used to generate or prune vectors.
// Usage: c++ -std=c++17 -O3 Enumerate.cpp -o enumerate && ./enumerate
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <set>
#include <utility>
#include <vector>
using Vec = std::vector<int>;
using Count = std::uint64_t;
Vec x;
std::set<Vec> observed;
Count total;

void test() {
    ++total;
    int count = 0;
    const int n = int(x.size());
    for (int d=1; d<n; ++d) {
        int c = 0;
        for (int i=0; i+d<n; ++i) c += x[i]*x[i+d];
        if (c != 0 && ++count>2) return;
    }
    observed.insert(x);
}

// The last coordinate is fixed by the sum. Earlier pruning uses only
// sum of squares remaining and the elementary Cauchy bound.
void visit(int i, int sum, int left) {
    const int slots = int(x.size())-i;
    if (slots==1) {
        if (sum!=0 && sum*sum==left) {
            x[i]=-sum;
            test();
        }
        return;
    }
    if (left==0 || sum*sum>slots*left) return;
    if (i) {
        x[i]=0;
        visit(i+1,sum,left);
    }
    for (int z=1; z*z<=left; ++z) {
        x[i]=z;
        visit(i+1,sum+z,left-z*z);
        if (i) {
            x[i]=-z;
            visit(i+1,sum-z,left-z*z);
        }
    }
}

std::set<Vec> prediction(int n, int energy) {
    std::set<Vec> expected;
    for (Vec p : {Vec{1,-1},Vec{1,1,-1,0,-1},Vec{1,1,-2,-1,1}}) {
        const int span = int(p.size())-1;
        if ((n-1)%span) continue;
        int e=0;
        for(int v:p) e+=v*v;
        while(e<energy) {
            for(int &v:p) v*=2;
            e*=4;
        }
        if(e!=energy) continue;
        Vec y(n,0);
        for(int i=0; i<=span; ++i) y[i*((n-1)/span)]=p[i];
        expected.insert(y);
        std::reverse(y.begin(),y.end());
        if (y[0]<0) for(int &v:y) v=-v;
        expected.insert(y);
    }
    return expected;
}
int main() {
    Count grand=0, passed=0;
    for(auto [energy,limit] : std::vector<std::pair<int,int>>{
           {2,18},{4,18},{8,18},{16,18},{32,12},{64,10},{128,9},{256,8}}) {
        Count subtotal=0, hits=0;
        for (int n=2; n<=limit; ++n) {
            total=0;
            observed.clear();
            x.assign(n,0);
            visit(0,0,energy);
            if(observed!=prediction(n,energy)) {
                std::cerr << "Mismatch at energy " << energy << ", length " << n << '\n';
                for(const auto& v:observed) {
                    for(int t:v) std::cerr << t << ' ';
                    std::cerr << '\n';
                }
                return 1;
            }
            subtotal+=total;
            hits+=observed.size();
        }
        std::cout << energy << ' ' << limit << ' ' << subtotal << ' ' << hits << std::endl;
        grand+=subtotal;
        passed+=hits;
    }
    std::cout << "Total " << grand << ' ' << passed << std::endl;
}
