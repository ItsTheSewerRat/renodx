"""Generate CPU tests for the production cache, optionally exercising Steam's actual wrapper.

The binary reproduction maps the pinned DLL without running DllMain, replaces
only lookups/allocation in that private test mapping, and supplies a fake Vulkan
dispatch table. No Steam process, game, driver, or installed DLL is modified.
"""
from pathlib import Path
import argparse
import hashlib

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('source', type=Path)
parser.add_argument('output', type=Path)
parser.add_argument('--steam-binary', action='store_true', help='Also reproduce against the hash-pinned installed Steam layer')
args = parser.parse_args()
source = args.source.read_text(encoding='utf-8-sig')
cache = source[source.index('class ImageCache {'):source.index('static ImageCache cache;')]
binary = Path('C:/Program Files (x86)/Steam/SteamOverlayVulkanLayer64.dll')
if args.steam_binary:
    assert hashlib.sha256(binary.read_bytes()).hexdigest() == '734beb561a897aae96808a4c9b03a5d7b9487c8ec2050c7302e45d746d0a1564'
prefix = r'''
#define NOMINMAX
#include <Windows.h>
#undef CreateSemaphore
#include <algorithm>
#include <atomic>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <mutex>
#include <new>
#include <thread>
#include <utility>
#include <vector>
using VkDevice=void*; using VkSwapchainKHR=void*; using VkImage=void*; using VkResult=int;
constexpr int VK_SUCCESS=0, VK_INCOMPLETE=5, VK_ERROR_OUT_OF_HOST_MEMORY=-1, VK_ERROR_INITIALIZATION_FAILED=-3;
using PFN_vkGetSwapchainImagesKHR=VkResult(*)(VkDevice,VkSwapchainKHR,uint32_t*,VkImage*);
'''
suffix = r'''
static unsigned data_calls=0,count_calls=0;
static int injected_error=0;
static int injected_data_result=0;
static uintptr_t image_base=100;
int Enumerate(VkDevice, VkSwapchainKHR, uint32_t* count, VkImage* data) {
 if(injected_error) return injected_error;
 if(!data){++count_calls;*count=3;return 0;}
 if(injected_data_result < 0) return injected_data_result;
 ++data_calls;unsigned n=std::min(*count,3u);
 if(injected_data_result == VK_INCOMPLETE) n=std::min(n,2u);
 for(unsigned i=0;i<n;++i)data[i]=reinterpret_cast<void*>(image_base+i);
 *count=n;return n<3?5:0;
}
alignas(16) static unsigned char context[0x400]{}, chain[0x200]{}, node[0x20]{};
static void* node_pointer=node;
static void* dispatch[80]{};
static std::vector<void*> records;
static std::vector<void*> allocations;
static uint64_t view_count=0,framebuffer_count=0,semaphore_count=0;
void* LookupDevice(void*,void*) { return context; }
void* LookupSwapchain(void*,void*,void*) { return &node_pointer; }
void* Allocate(size_t size) { void* p=std::calloc(1,size);assert(p);allocations.push_back(p);return p; }
int CreateView(void*,const void* info,void*,uint64_t* result) { assert(*static_cast<const int*>(info)==15);*result=++view_count;return 0; }
int CreateFramebuffer(void*,const void* info,void*,uint64_t* result) { assert(*static_cast<const int*>(info)==37);*result=++framebuffer_count;return 0; }
int CreateSemaphore(void*,const void* info,void*,uint64_t* result) { assert(*static_cast<const int*>(info)==9);*result=++semaphore_count;return 0; }
void Patch(void* target,void* replacement) {
 unsigned char jump[12]={0x48,0xb8};std::memcpy(jump+2,&replacement,8);jump[10]=0xff;jump[11]=0xe0;
 DWORD protection;assert(VirtualProtect(target,sizeof(jump),PAGE_EXECUTE_READWRITE,&protection));
 std::memcpy(target,jump,sizeof(jump));DWORD previous;assert(VirtualProtect(target,sizeof(jump),protection,&previous));FlushInstructionCache(GetCurrentProcess(),target,sizeof(jump));
}
int main() {
 ImageCache cache;void* device=reinterpret_cast<void*>(1);void* swapchain=reinterpret_cast<void*>(2);
 VkImage images[5]{};uint32_t count=1;
 assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==VK_INCOMPLETE && count==1 && images[0]==reinterpret_cast<void*>(100));
 assert(data_calls==1);
 for(unsigned i=0;i<100000;++i){count=5;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==0 && count==3);}
 count=0;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==5 && count==0);
 assert(cache.Enumerate(Enumerate,device,swapchain,&count,nullptr)==0 && count==3 && data_calls==1);
 std::vector<std::thread> workers;
 for(unsigned i=0;i<8;++i) workers.emplace_back([&]{for(unsigned j=0;j<5000;++j){VkImage local[3];uint32_t n=3;assert(cache.Enumerate(Enumerate,device,swapchain,&n,local)==0);}});
 for(auto& worker:workers)worker.join();assert(data_calls==1);
 bool destroyed=false;cache.DestroySwapchain(device,swapchain,[&]{destroyed=true;});assert(destroyed);
 image_base=200;count=3;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==0 && images[0]==reinterpret_cast<void*>(200) && data_calls==2);
 auto second_device=reinterpret_cast<void*>(3);count=3;assert(cache.Enumerate(Enumerate,second_device,swapchain,&count,images)==0 && data_calls==3);
 cache.DestroyDevice(device,[]{});count=3;assert(cache.Enumerate(Enumerate,second_device,swapchain,&count,images)==0 && data_calls==3);
 injected_error=-4;count=3;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==-4);injected_error=0;
 count=3;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==0 && data_calls==4);
 cache.SetEnabled(false);image_base=300;
 count=3;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==0 && data_calls==5 && images[0]==reinterpret_cast<void*>(300));
 count=3;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==0 && data_calls==6);
 cache.SetEnabled(true);image_base=400;workers.clear();
 for(unsigned i=0;i<8;++i) workers.emplace_back([&]{VkImage local[3];uint32_t n=3;assert(cache.Enumerate(Enumerate,device,swapchain,&n,local)==0 && local[0]==reinterpret_cast<void*>(400));});
 for(auto& worker:workers)worker.join();assert(data_calls==7);
 cache.DestroySwapchain(device,swapchain,[]{});injected_data_result=-2;
 count=3;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==-2 && data_calls==7);
 injected_data_result=VK_INCOMPLETE;count=1;images[1]=nullptr;
 assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==VK_INCOMPLETE && count==1 && images[1]==nullptr && data_calls==8);
 injected_data_result=0;count=5;assert(cache.Enumerate(Enumerate,device,swapchain,&count,images)==0 && count==3 && data_calls==9);
 puts("PASS: partial/count-only/zero-capacity queries, 100000 reads, concurrent first queries, recreation, device isolation, disable/re-enable, native failure/incomplete recovery");

 HMODULE module=LoadLibraryExW(L"C:/Program Files (x86)/Steam/SteamOverlayVulkanLayer64.dll",nullptr,DONT_RESOLVE_DLL_REFERENCES);assert(module);
 auto* base=reinterpret_cast<unsigned char*>(module);
 // Only this isolated test mapping uses these hash-verified private addresses.
 Patch(base+0x1450,reinterpret_cast<void*>(LookupDevice));Patch(base+0x2cd0,reinterpret_cast<void*>(LookupSwapchain));Patch(base+0x1d0d8,reinterpret_cast<void*>(Allocate));
 records.resize(100000);
 *reinterpret_cast<void***>(context)=dispatch;
 *reinterpret_cast<PFN_vkGetSwapchainImagesKHR*>(context+0x18)=Enumerate;
 *reinterpret_cast<void**>(node+0x18)=chain;
 *reinterpret_cast<void**>(chain+0x158)=records.data();
 *reinterpret_cast<void**>(chain+0x160)=records.data();
 *reinterpret_cast<void**>(chain+0x168)=records.data()+records.size();
 dispatch[0x150/8]=reinterpret_cast<void*>(CreateView);dispatch[0x208/8]=reinterpret_cast<void*>(CreateFramebuffer);dispatch[0xc8/8]=reinterpret_cast<void*>(CreateSemaphore);
 void* fake_device=nullptr;device=&fake_device;
 auto steam=reinterpret_cast<PFN_vkGetSwapchainImagesKHR>(GetProcAddress(module,"vkGetSwapchainImagesKHR"));assert(steam==reinterpret_cast<PFN_vkGetSwapchainImagesKHR>(base+0x18990));
 for(unsigned i=0;i<1000;++i){count=3;assert(steam(device,swapchain,&count,images)==0);}
 assert(view_count==3000 && framebuffer_count==3000 && semaphore_count==6000 && allocations.size()==3000);
 printf("REPRODUCED in Steam binary: 1000 repeated enumerations -> %llu views, %llu framebuffers, %llu semaphores, %zu retained records\n",view_count,framebuffer_count,semaphore_count,allocations.size());
 for(unsigned i=0;i<1000;++i){count=1;assert(steam(device,swapchain,&count,images)==VK_INCOMPLETE);}
 assert(view_count==4000 && framebuffer_count==4000 && semaphore_count==8000 && allocations.size()==4000);
 puts("REPRODUCED in Steam binary: 1000 partial one-image queries -> another 1000 views/framebuffers and 2000 semaphores");
 for(unsigned i=0;i<1000;++i){count=0;assert(steam(device,swapchain,&count,nullptr)==0 && count==3);}
 assert(view_count==4000 && allocations.size()==4000);
 ImageCache fixed;
 for(unsigned i=0;i<100000;++i){count=1+(i%3);assert(fixed.Enumerate(steam,device,swapchain,&count,images)==(count<3?VK_INCOMPLETE:VK_SUCCESS));}
 assert(view_count==4003 && framebuffer_count==4003 && semaphore_count==8006 && allocations.size()==4003);
 puts("PASS against Steam binary: 100000 cached queries -> only 3 additional views/framebuffers and 6 semaphores");
 for(void* allocation:allocations)std::free(allocation);
 FreeLibrary(module);
}
'''
if not args.steam_binary:
    suffix = suffix[:suffix.index(' HMODULE module=LoadLibraryExW')] + '}\n'
args.output.write_text(prefix + cache + suffix)
