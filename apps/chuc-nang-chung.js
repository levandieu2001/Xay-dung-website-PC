// ========= Thanh tìm kiếm toàn cục (UC04) ==========
function doGlobalSearch() {
  var input = document.getElementById("navSearchInput");
  if (!input) return;
  var kw = input.value.trim();
  if (kw.length > 0) {
    window.location.href = "SanPham.aspx?q=" + encodeURIComponent(kw);
  } else {
    window.location.href = "SanPham.aspx";
  }
}

// ========= Chuyển ảnh Banner Slider trên Trang chủ ==========
var slides = document.querySelectorAll(".img-all img");
var dots = document.querySelectorAll(".dot");
var currentIndex = 0;

function updateSlide() {
  if (slides.length === 0) return;
  var translateXValue = currentIndex * -100;
  slides.forEach(function (slide) {
    slide.style.transform = "translateX(" + translateXValue + "%)";
  });
  if (dots.length > 0) {
    dots.forEach(function (dot) {
      dot.classList.remove("active");
    });
    if (dots[currentIndex]) {
      dots[currentIndex].classList.add("active");
    }
  }
}

function nextSlide() {
  currentIndex++;
  if (currentIndex >= slides.length) {
    currentIndex = 0;
  }
  updateSlide();
}

if (slides.length > 0) {
  var slideInterval = setInterval(nextSlide, 4000);
  dots.forEach(function (dot, index) {
    dot.addEventListener("click", function () {
      currentIndex = index;
      updateSlide();
      clearInterval(slideInterval);
      slideInterval = setInterval(nextSlide, 4000);
    });
  });
}

// ========= Cập nhật số lượng giỏ hàng trên icon navbar (Huy hiệu tròn màu đỏ số trắng) ==========
function updateNavCartCount(newCount) {
  var badge = document.getElementById("navCartBadge");
  if (badge) {
    badge.innerText = newCount;
    if (newCount > 0) {
      badge.style.display = "flex";
      badge.classList.remove("has-items");
      void badge.offsetWidth;
      badge.classList.add("has-items");
    } else {
      badge.style.display = "none";
    }
  }

  var cartBtns = document.querySelectorAll(".nav-btn-cart, a[href='GioHang.aspx'] button");
  cartBtns.forEach(function (btn) {
    btn.classList.add("cart-bounce");
    setTimeout(function () {
      btn.classList.remove("cart-bounce");
    }, 450);
  });
}

// ========= Thêm vào giỏ hàng AJAX (Không chuyển trang, không popup thông báo làm phiền) ==========
function showCartError(message) {
  var box = document.getElementById("pcmCartError");
  if (!box) {
    box = document.createElement("div");
    box.id = "pcmCartError";
    box.setAttribute("role", "alert");
    box.className = "pcm-alert pcm-alert-error";
    box.style.cssText = "position:fixed;top:18px;left:50%;transform:translateX(-50%);width:min(94vw,520px);z-index:99999;padding:16px;background:#fff1f2;color:#991b1b;border:1px solid #fca5a5;border-radius:10px;box-shadow:0 5px 18px #0002";
    document.body.appendChild(box);
  }
  box.textContent = message;
  clearTimeout(box.dismissTimer);
  box.dismissTimer = setTimeout(function () { box.remove(); }, 6500);
}

function addToCartAjax(productId, qty, e) {
  if (e) {
    if (typeof e.preventDefault === "function") e.preventDefault();
    if (typeof e.stopPropagation === "function") e.stopPropagation();
  }
  qty = qty || 1;

  var targetBtn = e && e.currentTarget ? e.currentTarget : null;
  if (targetBtn) {
    if (targetBtn.dataset.busy === "1") return;
    targetBtn.dataset.busy = "1";
    targetBtn.style.opacity = "0.7";
  }

  fetch("GioHang.aspx?action=add&id=" + productId + "&qty=" + qty + "&ajax=1", {
    method: "POST",
    cache: "no-store",
    headers: { "X-Requested-With": "XMLHttpRequest" }
  })
    .then(function (response) {
      return response.json();
    })
    .then(function (data) {
      if (targetBtn) {
        delete targetBtn.dataset.busy;
        targetBtn.style.opacity = "1";
      }
      if (data && data.success) {
        // Chỉ cập nhật chấm đỏ trên icon giỏ hàng, hoàn toàn không hiện thông báo nổi
        updateNavCartCount(data.cartCount);
        var box = document.getElementById("pcmCartError");
        if (box) box.remove();
      } else {
        showCartError((data && data.message) || "Không thể thêm sản phẩm vào giỏ hàng.");
      }
    })
    .catch(function (err) {
      if (targetBtn) {
        delete targetBtn.dataset.busy;
        targetBtn.style.opacity = "1";
      }
      showCartError("Kết nối bị gián đoạn. Hãy kiểm tra giỏ hàng trước khi thử lại.");
    });
}


// ========= Slider Flash Deal trên Trang chủ (Tự động lướt & Bấm nút qua lại) ==========
(function initDealSlider() {
  function setupSlider() {
    var track = document.getElementById("dealTrack");
    var viewport = document.getElementById("dealViewport");
    var prevBtn = document.getElementById("dealPrevBtn");
    var nextBtn = document.getElementById("dealNextBtn");
    var container = document.getElementById("dealSliderContainer");

    if (!track || !viewport || !prevBtn || !nextBtn) return;

    var currentOffset = 0;
    var cardStep = 250; // card width (236px) + gap (14px)
    var autoTimer = null;

    function getMaxOffset() {
      var max = track.scrollWidth - viewport.clientWidth;
      return max > 0 ? max : 0;
    }

    function applyOffset(offset) {
      track.style.transform = "translateX(-" + offset + "px)";
    }

    function goNext() {
      var maxOffset = getMaxOffset();
      if (maxOffset <= 0) return;
      currentOffset += cardStep;
      if (currentOffset > maxOffset + 30) {
        currentOffset = 0;
      } else if (currentOffset > maxOffset) {
        currentOffset = maxOffset;
      }
      applyOffset(currentOffset);
    }

    function goPrev() {
      var maxOffset = getMaxOffset();
      if (maxOffset <= 0) return;
      currentOffset -= cardStep;
      if (currentOffset < -10) {
        currentOffset = maxOffset;
      } else if (currentOffset < 0) {
        currentOffset = 0;
      }
      applyOffset(currentOffset);
    }

    nextBtn.onclick = function (e) {
      if (e) { e.preventDefault(); e.stopPropagation(); }
      goNext();
      restartTimer();
    };

    prevBtn.onclick = function (e) {
      if (e) { e.preventDefault(); e.stopPropagation(); }
      goPrev();
      restartTimer();
    };

    function startTimer() {
      stopTimer();
      autoTimer = setInterval(goNext, 3500);
    }

    function stopTimer() {
      if (autoTimer) {
        clearInterval(autoTimer);
        autoTimer = null;
      }
    }

    function restartTimer() {
      stopTimer();
      startTimer();
    }

    if (container) {
      container.onmouseenter = stopTimer;
      container.onmouseleave = startTimer;
    }

    startTimer();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", setupSlider);
  } else {
    setupSlider();
  }
})();

// ========= Tăng / Giảm số lượng (+ -) ==========
function changeQty(inputId, delta, min, max) {
  var input = document.getElementById(inputId);
  if (!input) return;
  var currentVal = parseInt(input.value) || 1;
  var newVal = currentVal + delta;
  if (min !== undefined && newVal < min) newVal = min;
  if (max !== undefined && newVal > max) newVal = max;
  input.value = newVal;
  var evt = new Event("change", { bubbles: true });
  input.dispatchEvent(evt);
}

// ========= Tự động gợi ý tìm kiếm thông minh (Live Search Suggestion) ==========
(function initSearchAutocomplete() {
  function setup() {
    var searchInput = document.getElementById("navSearchInput");
    if (!searchInput) return;

    var container = searchInput.parentElement;
    if (container) {
      container.style.position = "relative";
    }

    var dropdown = document.getElementById("navSearchDropdown");
    if (!dropdown) {
      dropdown = document.createElement("div");
      dropdown.id = "navSearchDropdown";
      dropdown.className = "nav-search-dropdown";
      dropdown.style.display = "none";
      container.appendChild(dropdown);
    }

    var debounceTimer = null;
    var currentKeyword = "";
    var selectedIndex = -1;

    function closeDropdown() {
      dropdown.style.display = "none";
      dropdown.innerHTML = "";
      selectedIndex = -1;
    }

    function renderSuggestions(data) {
      if (!data || !data.results || data.results.length === 0) {
        dropdown.innerHTML = 
          '<div class="nav-search-header"><span>Gợi ý tìm kiếm</span></div>' +
          '<div class="nav-search-empty">Không tìm thấy sản phẩm nào khớp với "<strong>' + escapeHtml(data.keyword || "") + '</strong>"</div>';
        dropdown.style.display = "block";
        selectedIndex = -1;
        return;
      }

      selectedIndex = -1;

      var html = '<div class="nav-search-header">';
      html += '<span><i class="fa-solid fa-magnifying-glass" style="margin-right:5px; color:#697EE9;"></i>Sản phẩm gợi ý (' + data.results.length + ')</span>';
      html += '<span style="font-size:11px; text-transform:none; color:#94a3b8;">Nhấn Enter để tìm</span>';
      html += '</div>';

      data.results.forEach(function (p, idx) {
        html += '<a href="ChiTietSanPham.aspx?id=' + p.id + '" class="nav-search-item" data-index="' + idx + '">';
        html += '<img src="' + escapeHtml(p.imageUrl) + '" alt="' + escapeHtml(p.name) + '" class="nav-search-thumb" onerror="this.src=\'./anh pc/lap1.jpg\';" />';
        html += '<div class="nav-search-info">';
        html += '<div class="nav-search-title" title="' + escapeHtml(p.name) + '">' + escapeHtml(p.name) + '</div>';
        html += '<div class="nav-search-meta">';
        html += '<span class="nav-search-cat">' + escapeHtml(p.category) + '</span>';
        if (p.brand) {
          html += '<span style="color:#64748b; font-size:11.5px;">• ' + escapeHtml(p.brand) + '</span>';
        }
        html += '</div>';
        html += '</div>';
        html += '<div class="nav-search-price-col">';
        html += '<div class="nav-search-price">' + escapeHtml(p.priceFormatted) + '</div>';
        if (p.oldPriceFormatted) {
          html += '<div class="nav-search-oldprice">' + escapeHtml(p.oldPriceFormatted) + '</div>';
        }
        html += '</div>';
        html += '</a>';
      });

      html += '<a href="SanPham.aspx?q=' + encodeURIComponent(data.keyword) + '" class="nav-search-footer">';
      html += '<i class="fa-solid fa-arrow-right-long" style="margin-right:6px;"></i>Xem tất cả <strong>' + data.total + '</strong> kết quả cho "' + escapeHtml(data.keyword) + '" →';
      html += '</a>';

      dropdown.innerHTML = html;
      dropdown.style.display = "block";
    }

    function fetchSuggestions(kw) {
      if (!kw || kw.length < 1) {
        closeDropdown();
        return;
      }
      fetch("GoiYTimKiem.ashx?q=" + encodeURIComponent(kw))
        .then(function (res) { return res.json(); })
        .then(function (data) {
          if (searchInput.value.trim() === kw) {
            renderSuggestions(data);
          }
        })
        .catch(function (err) {
          console.error("Lỗi tìm kiếm gợi ý:", err);
        });
    }

    function escapeHtml(str) {
      if (!str) return "";
      return String(str)
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#039;");
    }

    searchInput.addEventListener("input", function () {
      var kw = this.value.trim();
      if (kw === currentKeyword) return;
      currentKeyword = kw;
      clearTimeout(debounceTimer);
      if (kw.length === 0) {
        closeDropdown();
        return;
      }
      debounceTimer = setTimeout(function () {
        fetchSuggestions(kw);
      }, 200);
    });

    searchInput.addEventListener("focus", function () {
      var kw = this.value.trim();
      if (kw.length > 0) {
        fetchSuggestions(kw);
      }
    });

    searchInput.addEventListener("keydown", function (e) {
      if (dropdown.style.display === "none") return;

      var items = dropdown.querySelectorAll(".nav-search-item");
      if (items.length === 0) return;

      if (e.key === "ArrowDown") {
        e.preventDefault();
        selectedIndex++;
        if (selectedIndex >= items.length) selectedIndex = 0;
        updateHighlight(items);
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        selectedIndex--;
        if (selectedIndex < 0) selectedIndex = items.length - 1;
        updateHighlight(items);
      } else if (e.key === "Enter") {
        if (selectedIndex >= 0 && items[selectedIndex]) {
          e.preventDefault();
          items[selectedIndex].click();
        }
      } else if (e.key === "Escape") {
        closeDropdown();
      }
    });

    function updateHighlight(items) {
      items.forEach(function (el, idx) {
        if (idx === selectedIndex) {
          el.classList.add("selected");
          el.scrollIntoView({ block: "nearest" });
        } else {
          el.classList.remove("selected");
        }
      });
    }

    document.addEventListener("click", function (e) {
      if (container && !container.contains(e.target)) {
        closeDropdown();
      }
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", setup);
  } else {
    setup();
  }
})();

// Account dropdown (Đăng nhập / Đăng ký)
(function () {
  function initAccountDropdown() {
    var wrap = document.getElementById("accountMenuWrap");
    var btn = document.getElementById("accountToggleBtn");
    if (!wrap || !btn) return;

    btn.addEventListener("click", function (e) {
      e.preventDefault();
      e.stopPropagation();
      var isOpen = wrap.classList.toggle("open");
      btn.setAttribute("aria-expanded", isOpen ? "true" : "false");
    });

    document.addEventListener("click", function (e) {
      if (!wrap.contains(e.target)) {
        wrap.classList.remove("open");
        btn.setAttribute("aria-expanded", "false");
      }
    });

    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape") {
        wrap.classList.remove("open");
        btn.setAttribute("aria-expanded", "false");
      }
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initAccountDropdown);
  } else {
    initAccountDropdown();
  }
})();

// So sánh 2 sản phẩm (Sticky Compare Bar + localStorage)
(function () {
  var STORAGE_KEY = "pcm_compare_list";

  function getList() {
    try {
      var raw = localStorage.getItem(STORAGE_KEY);
      var arr = raw ? JSON.parse(raw) : [];
      return Array.isArray(arr) ? arr.slice(0, 2) : [];
    } catch (e) {
      return [];
    }
  }

  function saveList(list) {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(list.slice(0, 2)));
    } catch (e) {}
  }

  function esc(str) {
    return String(str || "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function syncCompareUI() {
    var list = getList();
    var ids = list.map(function (x) { return String(x.id); });

    // Cập nhật trạng thái nút trên từng thẻ sản phẩm
    var btns = document.querySelectorAll(".btn-compare-card");
    for (var i = 0; i < btns.length; i++) {
      var b = btns[i];
      var bid = String(b.getAttribute("data-id"));
      var span = b.querySelector("span");
      if (ids.indexOf(bid) !== -1) {
        b.classList.add("active");
        if (span) span.textContent = "Đã chọn";
      } else {
        b.classList.remove("active");
        if (span) span.textContent = "So sánh";
      }
    }

    // Cập nhật thanh sticky dưới đáy
    var bar = document.getElementById("compareBar");
    var slots = document.getElementById("compareSlots");
    var goBtn = document.getElementById("compareNowBtn");
    var countEl = document.getElementById("compareCountLabel");
    if (!bar || !slots) return;

    if (list.length === 0) {
      bar.style.display = "none";
      return;
    }

    bar.style.display = "block";
    var html = "";
    for (var j = 0; j < 2; j++) {
      if (list[j]) {
        var it = list[j];
        html += '<div class="compare-slot-item">'
          + '<img src="' + esc(it.img) + '" alt="" />'
          + '<div class="compare-slot-info">'
          + '<div class="compare-slot-name" title="' + esc(it.name) + '">' + esc(it.name) + '</div>'
          + '<div class="compare-slot-price">' + esc(it.price) + '</div>'
          + '</div>'
          + '<button type="button" class="compare-slot-remove" onclick="removeCompareItem(' + it.id + ');" title="Bỏ sản phẩm này"><i class="fa-solid fa-xmark"></i></button>'
          + '</div>';
      } else {
        html += '<div class="compare-slot-empty"><i class="fa-solid fa-plus"></i> Chọn thêm 1 sản phẩm</div>';
      }
    }
    slots.innerHTML = html;

    if (countEl) countEl.textContent = String(list.length);
    if (goBtn) {
      if (list.length === 2) {
        goBtn.removeAttribute("disabled");
      } else {
        goBtn.setAttribute("disabled", "disabled");
      }
    }
  }

  window.toggleCompareProduct = function (btn, ev) {
    if (ev) {
      ev.preventDefault();
      ev.stopPropagation();
    }
    var id = parseInt(btn.getAttribute("data-id"), 10);
    if (!id) return;

    var list = getList();
    var idx = -1;
    for (var i = 0; i < list.length; i++) {
      if (parseInt(list[i].id, 10) === id) {
        idx = i;
        break;
      }
    }

    if (idx !== -1) {
      list.splice(idx, 1);
    } else {
      if (list.length >= 2) {
        // Thay thế sản phẩm đầu tiên hoặc thông báo nhẹ để luôn so sánh 2 SP
        list.shift();
      }
      list.push({
        id: id,
        name: btn.getAttribute("data-name") || "",
        img: btn.getAttribute("data-img") || "",
        price: btn.getAttribute("data-price") || ""
      });
    }

    saveList(list);
    syncCompareUI();
  };

  window.removeCompareItem = function (id) {
    var list = getList().filter(function (x) { return parseInt(x.id, 10) !== parseInt(id, 10); });
    saveList(list);
    syncCompareUI();
  };

  window.clearCompareList = function () {
    saveList([]);
    syncCompareUI();
  };

  window.goToComparePage = function () {
    var list = getList();
    if (list.length < 2) return;
    window.location.href = "SoSanh.aspx?id1=" + list[0].id + "&id2=" + list[1].id;
  };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", syncCompareUI);
  } else {
    syncCompareUI();
  }
})();