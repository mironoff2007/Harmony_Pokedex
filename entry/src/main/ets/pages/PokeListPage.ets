import { ContentViewState, FailureViewState, ViewState, ViewStateFactoryType, ViewStateGeneric } from '../common/State';
import { Pokemon } from '../model/Pokemon';
import { PokeListViewModel } from '../viewmodel/pokelist/PokeListViewModel';
import { PokeListState } from '../viewmodel/pokelist/PokeListState';
import { RouteConstants } from './RouteConstants';
import router from '@ohos.router';
import { PokeDetailParams } from '../viewmodel/pokedetail/PokeDetailParams';
import { PokeListAdapter } from '../viewmodel/pokelist/PokeListAdapter';

let storage: LocalStorage = new LocalStorage();

@Entry(storage)
@ComponentV2
struct PokeListPage {
  private listAdapter: PokeListAdapter = new PokeListAdapter();
  private pokeListViewModel: PokeListViewModel = new PokeListViewModel(storage, this.listAdapter);
  @Local message: string = 'PokeListPage';
  @Local progressVal: number = 0;
  @Local isLoading: boolean = true;
  private intervalLoading: number = -1;
  private pageVisible: boolean = false;
  private loadingRings: number = 0;

  aboutToAppear() {
    this.pokeListViewModel = new PokeListViewModel(storage, this.listAdapter)
    this.pokeListViewModel.getPokemons()
  }

  onPageShow(): void {
    this.pageVisible = true;
    this.startLoadingTimer();
  }

  private onRingAppear(): void {
    this.loadingRings++;
    this.startLoadingTimer();
  }

  private onRingDisappear(): void {
    this.loadingRings--;
    if (this.loadingRings === 0) {
      this.stopLoadingTimer();
    }
  }

  private startLoadingTimer(): void {
    if (!this.pageVisible || this.loadingRings === 0 || this.intervalLoading !== -1) {
      return;
    }
    this.intervalLoading = setInterval((): void => {
      this.progressVal = this.progressVal >= 100 ?
        0 : (this.progressVal + 5);
    }, 50);
  }

  onPageHide(): void {
    this.pageVisible = false;
    this.stopLoadingTimer();
  }

  aboutToDisappear(): void {
    this.stopLoadingTimer();
  }

  private stopLoadingTimer(): void {
    if (this.intervalLoading !== -1) {
      clearInterval(this.intervalLoading);
      this.intervalLoading = -1;
    }
  }

  build() {
    if (ViewState.isLoading(this.pokeListViewModel.state)) {
      Stack({ alignContent: Alignment.Center }) {
        Progress({ value: 0, total: 100, type: ProgressType.Ring })
          .width(100)
          .value(this.progressVal)
          .onAppear((): void => this.onRingAppear())
          .onDisAppear((): void => this.onRingDisappear())
      }.width('100%').height('100%')
    } else if (ViewState.isContent(this.pokeListViewModel.state)) {
      Stack() {
        List() {
          LazyForEach(this.listAdapter, (item: Pokemon) => {
            ListItem() {
              if (item.picUrl.length != 0) {
                Row() {
                  Text(item.name)
                    .fontSize(40)
                    .fontWeight(FontWeight.Bold)
                  Image(item.picUrl)
                    .height(120)
                    .objectFit(ImageFit.Fill)
                }
                .alignItems(VerticalAlign.Center)
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  console.info("click poke-" + item.name)
                  const params: PokeDetailParams = { name: item.name }
                  router.pushUrl({ url: RouteConstants.POKE_DETAILS, params: params })
                })
              } else {
                Row() {
                  Text(item.name)
                    .fontSize(40)
                    .fontWeight(FontWeight.Bold)
                  Progress({ value: 0, total: 100, type: ProgressType.Ring })
                    .width(20)
                    .value(this.progressVal)
                    .onAppear((): void => this.onRingAppear())
                    .onDisAppear((): void => this.onRingDisappear())
                }
                .alignItems(VerticalAlign.Center)
                .justifyContent(FlexAlign.Center)
                .onAppear(() => {
                  console.info("draw-" + item.name)
                  if (item.picUrl == "") {
                    this.pokeListViewModel.getPokeInfo(item)
                  }
                })
              }
            }
            .height(120)
            .width('100%')
          }, (item: Pokemon, index) => index + JSON.stringify(item));
        }
        .width('100%')
        .height('100%')
        .divider({
          strokeWidth: '0.5vp',
          color: '#0D000000'
        })
      }
      .height('100%')
      .width('100%')
    } else if (ViewState.isFailure(this.pokeListViewModel.state)) {
      Stack({ alignContent: Alignment.Center }) {
          Text("Error-" + this.pokeListViewModel.getError())
      }.width('100%').height('100%')
    } else {

    }
  }
}